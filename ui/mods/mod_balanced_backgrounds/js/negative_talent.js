/* =========================================================================================
 * Balanced Backgrounds - Character Screen Stats Hooks
 * =========================================================================================
 * 1. Displays native PNG icons (`gfx/ui/icons/talent_-1.png` for single red X and
 *    `gfx/ui/icons/talent_-2.png` for double red XX) in the Character Screen talent slot
 *    whenever an attribute has a negative talent (`-1` or `-2`).
 * 2. Adds an "Endgame Potential" checkbox toggle to the Character Screen stats panel.
 *    When checked, shrinks the 8 middle-column attribute progressbars away from the right
 *    side and shows each attribute's expected Level-11 value (including traits, permanent
 *    injuries, and talent stars/Xs while ignoring armor, weapons, and temporary injuries).
 * ========================================================================================= */

var BalancedBackgrounds = window.BalancedBackgrounds || { Hooks: {} };
window.BalancedBackgrounds = BalancedBackgrounds;
if (BalancedBackgrounds.ShowEndgamePotential === undefined)
{
	BalancedBackgrounds.ShowEndgamePotential = false;
}

(function ()
{
	if (typeof CharacterScreenStatsModule === 'undefined' || !CharacterScreenStatsModule.prototype)
	{
		return;
	}

	var TALENT_ROW_MAP = [
		{ rowKey: 'Hitpoints',    altRowKeys: [],                             iconName: 'health.png',         dataKey: 'hitpointsTalent',    projKey: 'bbProjHitpoints' },
		{ rowKey: 'Fatigue',      altRowKeys: ['MaximumFatigue', 'Stamina'],  iconName: 'fatigue.png',        dataKey: 'fatigueTalent',      projKey: 'bbProjFatigue' },
		{ rowKey: 'Bravery',      altRowKeys: ['Resolve'],                    iconName: 'bravery.png',        dataKey: 'braveryTalent',      projKey: 'bbProjBravery' },
		{ rowKey: 'Initiative',   altRowKeys: [],                             iconName: 'initiative.png',     dataKey: 'initiativeTalent',   projKey: 'bbProjInitiative' },
		{ rowKey: 'MeleeSkill',   altRowKeys: [],                             iconName: 'melee_skill.png',    dataKey: 'meleeSkillTalent',   projKey: 'bbProjMeleeSkill' },
		{ rowKey: 'RangeSkill',   altRowKeys: ['RangedSkill'],                iconName: 'ranged_skill.png',   dataKey: 'rangeSkillTalent',   projKey: 'bbProjRangeSkill' },
		{ rowKey: 'MeleeDefense', altRowKeys: [],                             iconName: 'melee_defense.png',  dataKey: 'meleeDefenseTalent', projKey: 'bbProjMeleeDefense' },
		{ rowKey: 'RangeDefense', altRowKeys: ['RangedDefense'],              iconName: 'ranged_defense.png', dataKey: 'rangeDefenseTalent', projKey: 'bbProjRangeDefense' }
	];

	function normalizeTalentValue(_val)
	{
		if (typeof _val !== 'number')
		{
			return 0;
		}
		if (_val >= 128 && _val <= 255)
		{
			return _val - 256;
		}
		return _val;
	}

	function findStatsRow(_rows, _entry)
	{
		if (!_rows || !_entry)
		{
			return null;
		}

		if (_rows[_entry.rowKey])
		{
			return _rows[_entry.rowKey];
		}

		if (_entry.altRowKeys)
		{
			for (var i = 0; i < _entry.altRowKeys.length; ++i)
			{
				if (_rows[_entry.altRowKeys[i]])
				{
					return _rows[_entry.altRowKeys[i]];
				}
			}
		}

		if (_entry.iconName)
		{
			for (var key in _rows)
			{
				if (!_rows.hasOwnProperty(key))
				{
					continue;
				}
				var candidate = _rows[key];
				if (candidate && typeof candidate.IconPath === 'string' && candidate.IconPath.indexOf(_entry.iconName) !== -1)
				{
					return candidate;
				}
			}
		}

		return null;
	}

	function unwrapImage(_el)
	{
		if (!_el || _el.length === 0)
		{
			return null;
		}
		if (_el.is('img'))
		{
			return _el;
		}
		var nested = _el.find('img:first');
		if (nested && nested.length > 0)
		{
			return nested;
		}
		return null;
	}

	function findTalentImage(_rowObj)
	{
		if (!_rowObj)
		{
			return null;
		}

		// After masking negative talents to `1` during Vanilla's `setProgressbarValues`,
		// Vanilla itself sets `src` to `.../talent_1.png` on the exact talent `<img>`.
		if (_rowObj.Row && _rowObj.Row.length > 0)
		{
			var srcImg = _rowObj.Row.find('img[src*="talent_"]').first();
			if (srcImg && srcImg.length > 0)
			{
				return srcImg;
			}
		}

		var fromTalent = unwrapImage(_rowObj.Talent);
		if (fromTalent)
		{
			return fromTalent;
		}

		var fromTalentImage = unwrapImage(_rowObj.TalentImage);
		if (fromTalentImage)
		{
			return fromTalentImage;
		}

		if (_rowObj.Row && _rowObj.Row.length > 0)
		{
			var fallbackImg = _rowObj.Row.find('img.talent, .talent img, img[src*="talent"]').first();
			if (fallbackImg && fallbackImg.length > 0)
			{
				return fallbackImg;
			}
		}

		if (_rowObj.Progressbar && _rowObj.Progressbar.length > 0)
		{
			var pbImg = _rowObj.Progressbar.parent().find('img[src*="talent_"]').first();
			if (pbImg && pbImg.length > 0)
			{
				return pbImg;
			}
		}

		return null;
	}

	CharacterScreenStatsModule.prototype.mBBProjectedToggleContainer = null;
	CharacterScreenStatsModule.prototype.mBBProjectedToggleCheckbox = null;
	CharacterScreenStatsModule.prototype.mBBLastStatsData = null;

	CharacterScreenStatsModule.prototype.bbOnEndgamePotentialToggled = function (_checked)
	{
		BalancedBackgrounds.ShowEndgamePotential = !!_checked;
		this.bbUpdateProjectedStatsDisplay();
	};

	CharacterScreenStatsModule.prototype.bbUpdateProjectedStatsDisplay = function ()
	{
		if (!this.mMiddleStatsRows)
		{
			return;
		}

		var show = !!BalancedBackgrounds.ShowEndgamePotential;
		var data = this.mBBLastStatsData;

		for (var i = 0; i < TALENT_ROW_MAP.length; ++i)
		{
			var entry = TALENT_ROW_MAP[i];
			var rowObj = findStatsRow(this.mMiddleStatsRows, entry);
			if (!rowObj || !rowObj.Progressbar || rowObj.Progressbar.length === 0)
			{
				continue;
			}

			var pb = rowObj.Progressbar;
			var pbParent = pb.parent();
			if (!pbParent || pbParent.length === 0)
			{
				continue;
			}

			var labelEl = rowObj._bbProjLabel;
			if (!labelEl || labelEl.length === 0 || labelEl.parent()[0] !== pbParent[0])
			{
				labelEl = pbParent.children('.bb-projected-stat-value:first');
				if (labelEl.length === 0)
				{
					labelEl = $('<div class="bb-projected-stat-value text-font-normal"/>');
					labelEl.hide();
					pbParent.append(labelEl);
				}
				rowObj._bbProjLabel = labelEl;
			}

			if (show && data && data[entry.projKey] !== undefined && data[entry.projKey] !== null)
			{
				if (!pb.data('bb-orig-width'))
				{
					var measuredW = pb.width();
					if (measuredW > 40)
					{
						pb.data('bb-orig-width', measuredW);
					}
				}

				if (pbParent.css('position') === 'static')
				{
					pbParent.css('position', 'relative');
				}

				pb.addClass('bb-proj-shrunk-bar');

				var origW = pb.data('bb-orig-width');
				if (origW && origW > 40)
				{
					var reserveW = Math.max(30, Math.round(origW * 0.27));
					var shrunkW = origW - reserveW;
					pb.css('width', shrunkW + 'px');

					var pos = pb.position();
					var barH = pb.outerHeight() || 22;
					labelEl.css({
						top: (pos ? pos.top : 0) + 'px',
						left: ((pos ? pos.left : 0) + shrunkW + 2) + 'px',
						width: (reserveW - 2) + 'px',
						height: barH + 'px',
						'line-height': barH + 'px'
					});
				}
				else
				{
					pb.css('width', '');
					labelEl.css({ top: '', left: '', width: '', height: '', 'line-height': '' });
				}

				labelEl.text('' + data[entry.projKey]);
				labelEl.show();
			}
			else
			{
				pb.css('width', '');
				pb.removeClass('bb-proj-shrunk-bar');
				labelEl.hide();
			}
		}
	};

	// Inject the "Endgame Potential" checkbox into the Character Screen stats panel.
	BalancedBackgrounds.Hooks.CharacterScreenStatsModule_createDIV = CharacterScreenStatsModule.prototype.createDIV;
	CharacterScreenStatsModule.prototype.createDIV = function (_parentDiv)
	{
		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_createDIV.call(this, _parentDiv);

		var self = this;
		var host = this.mContainer || _parentDiv;
		if (!host || host.length === 0)
		{
			return;
		}

		if (host.css('position') === 'static')
		{
			host.css('position', 'relative');
		}

		var isChecked = !!BalancedBackgrounds.ShowEndgamePotential;
		this.mBBProjectedToggleContainer = $('<div class="bb-projected-toggle-container"/>');
		this.mBBProjectedToggleCheckbox = $('<input type="checkbox" class="bb-projected-toggle-checkbox" id="cb-bb-endgame-potential"/>');
		if (isChecked)
		{
			this.mBBProjectedToggleCheckbox.prop('checked', true);
		}
		var label = $('<label class="text-font-normal font-color-subtitle bb-projected-toggle-label" for="cb-bb-endgame-potential">Endgame Potential</label>');

		this.mBBProjectedToggleContainer.append(this.mBBProjectedToggleCheckbox);
		this.mBBProjectedToggleContainer.append(label);
		host.append(this.mBBProjectedToggleContainer);

		if (typeof this.mBBProjectedToggleCheckbox.iCheck === 'function')
		{
			this.mBBProjectedToggleCheckbox.iCheck({
				checkboxClass: 'icheckbox_flat-orange',
				radioClass: 'iradio_flat-orange',
				increaseArea: '30%'
			});

			this.mBBProjectedToggleCheckbox.on('ifChecked ifUnchecked', null, this, function (_event)
			{
				self.bbOnEndgamePotentialToggled(_event.type === 'ifChecked');
			});
		}
		else
		{
			this.mBBProjectedToggleCheckbox.on('change', function ()
			{
				self.bbOnEndgamePotentialToggled(self.mBBProjectedToggleCheckbox.prop('checked') === true);
			});
		}

		if (typeof this.mBBProjectedToggleContainer.bindTooltip === 'function')
		{
			this.mBBProjectedToggleContainer.bindTooltip({
				contentType: 'ui-element',
				elementId: 'character-screen.stats-module.EndgamePotentialCheckbox'
			});
		}
	};

	// Clean up checkbox DOM elements and tooltip bindings on destroy.
	if (typeof CharacterScreenStatsModule.prototype.destroyDIV === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_destroyDIV = CharacterScreenStatsModule.prototype.destroyDIV;
		CharacterScreenStatsModule.prototype.destroyDIV = function ()
		{
			if (this.mBBProjectedToggleContainer !== null)
			{
				if (typeof this.mBBProjectedToggleContainer.unbindTooltip === 'function')
				{
					this.mBBProjectedToggleContainer.unbindTooltip();
				}
				this.mBBProjectedToggleContainer.remove();
				this.mBBProjectedToggleContainer = null;
			}
			this.mBBProjectedToggleCheckbox = null;
			this.mBBLastStatsData = null;

			BalancedBackgrounds.Hooks.CharacterScreenStatsModule_destroyDIV.call(this);
		};
	}

	BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setProgressbarValues = CharacterScreenStatsModule.prototype.setProgressbarValues;
	CharacterScreenStatsModule.prototype.setProgressbarValues = function (_data)
	{
		this.mBBLastStatsData = _data;
		var negativeValues = {};
		var rawNegativeValues = {};

		if (_data !== null && _data !== undefined)
		{
			for (var i = 0; i < TALENT_ROW_MAP.length; ++i)
			{
				var entry = TALENT_ROW_MAP[i];
				var rawVal = _data[entry.dataKey];
				var val = normalizeTalentValue(rawVal);
				if (val < 0)
				{
					negativeValues[entry.rowKey] = val;
					rawNegativeValues[entry.rowKey] = rawVal;
					// Temporarily pass `1` so Vanilla's own 1-star code path unhides the talent
					// image (removing `.display-none`), applies its exact `3.6rem x 1.8rem`
					// sizing/positioning, and sets `src` to `talent_1.png`.
					_data[entry.dataKey] = 1;
				}
			}
		}

		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setProgressbarValues.call(this, _data);

		if (_data !== null && _data !== undefined)
		{
			for (var j = 0; j < TALENT_ROW_MAP.length; ++j)
			{
				var item = TALENT_ROW_MAP[j];
				if (negativeValues[item.rowKey] !== undefined)
				{
					_data[item.dataKey] = rawNegativeValues[item.rowKey];
				}
			}
		}

		if (this.mContainer && this.mContainer.length > 0)
		{
			this.mContainer.find('.bb-negative-talent-img').removeClass('bb-negative-talent-img');
		}

		if (this.mMiddleStatsRows)
		{
			for (var k = 0; k < TALENT_ROW_MAP.length; ++k)
			{
				var rowEntry = TALENT_ROW_MAP[k];
				var rowKey = rowEntry.rowKey;
				var rowObj = findStatsRow(this.mMiddleStatsRows, rowEntry);
				if (!rowObj)
				{
					continue;
				}

				var negVal = negativeValues[rowKey];
				if (negVal === undefined)
				{
					continue;
				}

				var talentImg = findTalentImage(rowObj);
				if (!talentImg || talentImg.length === 0)
				{
					continue;
				}

				var iconIdx = negVal <= -2 ? -2 : -1;
				talentImg.attr('src', Path.GFX + 'ui/icons/talent_' + iconIdx + '.png');
				talentImg.removeClass('display-none');
				talentImg.parent().removeClass('display-none');
				talentImg.addClass('bb-negative-talent-img');
			}

			// In standalone Vanilla (without Reforged), include entityId on attribute row
			// tooltip bindings so tooltip_events can append the level-up gain range.
			if (typeof Reforged === 'undefined' && this.mDataSource && typeof this.mDataSource.getSelectedBrother === 'function')
			{
				var selectedBrother = this.mDataSource.getSelectedBrother();
				if (selectedBrother !== null && selectedBrother !== undefined && typeof CharacterScreenIdentifier !== 'undefined')
				{
					var entityID = selectedBrother[CharacterScreenIdentifier.Entity.Id];
					if (entityID !== undefined)
					{
						$.each(this.mMiddleStatsRows, function (_key, _value)
						{
							if (_value && _value.Row && _value.TooltipId && typeof _value.Row.bindTooltip === 'function')
							{
								_value.Row.unbindTooltip();
								_value.Row.bindTooltip({ contentType: 'ui-element', elementId: _value.TooltipId, entityId: entityID });
							}
						});
					}
				}
			}

			this.bbUpdateProjectedStatsDisplay();
		}
	};
})();
