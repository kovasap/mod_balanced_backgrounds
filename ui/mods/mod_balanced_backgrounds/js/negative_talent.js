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

	function findStatsRowInMap(_rows, _entry)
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

	// Search both left and middle stats columns (HP/Fat/Res/Ini live in mLeftStatsRows
	// while MAtk/RAtk/MDef/RDef live in mMiddleStatsRows).
	function findStatsRow(_module, _entry)
	{
		if (!_module || !_entry)
		{
			return null;
		}

		return findStatsRowInMap(_module.mMiddleStatsRows, _entry)
			|| findStatsRowInMap(_module.mLeftStatsRows, _entry)
			|| findStatsRowInMap(_module.mRightStatsRows, _entry);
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

		// If `_rowObj` itself is a jQuery element (e.g. passed directly to `setTalentValue`).
		if (typeof _rowObj.is === 'function')
		{
			var direct = unwrapImage(_rowObj);
			if (direct)
			{
				return direct;
			}
			var inside = _rowObj.find('img[src*="talent_"]').first();
			if (inside && inside.length > 0)
			{
				return inside;
			}
		}

		// After masking negative talents to `1` during Vanilla's `setProgressbarValues` /
		// `setTalentValue`, Vanilla itself sets `src` to `.../talent_1.png` on the exact `<img>`.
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

		// Scan every jQuery property on `_rowObj` for an `<img>` whose `src` contains `talent_`.
		for (var prop in _rowObj)
		{
			if (!_rowObj.hasOwnProperty(prop))
			{
				continue;
			}
			var val = _rowObj[prop];
			if (val && typeof val.is === 'function' && typeof val.find === 'function')
			{
				if (val.is('img[src*="talent_"]'))
				{
					return val;
				}
				var nestedSrc = val.find('img[src*="talent_"]').first();
				if (nestedSrc && nestedSrc.length > 0)
				{
					return nestedSrc;
				}
			}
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

	function applyNegativeTalentToElement(_target, _negVal)
	{
		if (!_target || typeof _negVal !== 'number' || _negVal >= 0)
		{
			return false;
		}

		var iconIdx = _negVal <= -2 ? -2 : -1;
		var negSrc = Path.GFX + 'ui/icons/talent_' + iconIdx + '.png';
		var talentImg = findTalentImage(_target);

		if (talentImg && talentImg.length > 0)
		{
			talentImg.attr('src', negSrc);
			talentImg.removeClass('display-none');
			talentImg.parent().removeClass('display-none');
			if (talentImg.css('display') === 'none')
			{
				talentImg.show();
			}
			talentImg.addClass('bb-negative-talent-img');
			return true;
		}

		// Fallback if a row renders talent via CSS `background-image` instead of `<img>`.
		if (_target.Row && _target.Row.length > 0)
		{
			var swappedBg = false;
			_target.Row.find('*').each(function ()
			{
				var el = $(this);
				var bg = el.css('background-image');
				if (typeof bg === 'string' && bg.indexOf('talent_') !== -1)
				{
					el.css('background-image', bg.replace(/talent_-?\d+\.png/g, 'talent_' + iconIdx + '.png'));
					el.removeClass('display-none');
					el.addClass('bb-negative-talent-img');
					swappedBg = true;
					return false;
				}
			});
			return swappedBg;
		}

		return false;
	}

	CharacterScreenStatsModule.prototype.mBBProjectedToggleContainer = null;
	CharacterScreenStatsModule.prototype.mBBProjectedToggleCheckbox = null;
	CharacterScreenStatsModule.prototype.mBBLastStatsData = null;
	CharacterScreenStatsModule.prototype.mBBProjRefreshTimers = null;

	CharacterScreenStatsModule.prototype.bbClearProjectedRefreshTimers = function ()
	{
		if (this.mBBProjRefreshTimers)
		{
			for (var i = 0; i < this.mBBProjRefreshTimers.length; ++i)
			{
				clearTimeout(this.mBBProjRefreshTimers[i]);
			}
		}
		this.mBBProjRefreshTimers = [];
	};

	CharacterScreenStatsModule.prototype.bbScheduleProjectedStatsRefresh = function ()
	{
		var self = this;
		this.bbClearProjectedRefreshTimers();
		this.bbUpdateProjectedStatsDisplay();

		// Re-align once the Character Screen finishes becoming visible / laying out.
		var delays = [0, 50, 150];
		for (var i = 0; i < delays.length; ++i)
		{
			this.mBBProjRefreshTimers.push(setTimeout(function ()
			{
				if (self.mBBLastStatsData !== null)
				{
					self.bbUpdateProjectedStatsDisplay();
				}
			}, delays[i]));
		}
	};

	CharacterScreenStatsModule.prototype.bbOnEndgamePotentialToggled = function (_checked)
	{
		BalancedBackgrounds.ShowEndgamePotential = !!_checked;
		this.bbUpdateProjectedStatsDisplay();
	};

	CharacterScreenStatsModule.prototype.bbUpdateProjectedStatsDisplay = function ()
	{
		if (!this.mMiddleStatsRows && !this.mLeftStatsRows)
		{
			return;
		}

		var show = !!BalancedBackgrounds.ShowEndgamePotential;
		var data = this.mBBLastStatsData;

		for (var i = 0; i < TALENT_ROW_MAP.length; ++i)
		{
			var entry = TALENT_ROW_MAP[i];
			var rowObj = findStatsRow(this, entry);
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
				var isVisible = pb.is(':visible') && pb.outerHeight() > 8;

				if (isVisible && !pb.data('bb-orig-width'))
				{
					var wasShrunk = pb.hasClass('bb-proj-shrunk-bar');
					if (wasShrunk)
					{
						pb.css('width', '');
						pb.removeClass('bb-proj-shrunk-bar');
					}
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
				if (isVisible && origW && origW > 40)
				{
					var reserveW = Math.max(30, Math.round(origW * 0.27));
					var shrunkW = origW - reserveW;
					pb.css('width', shrunkW + 'px');

					var pos = pb.position();
					var barH = pb.outerHeight();
					labelEl.css({
						top: (pos ? Math.round(pos.top) : 0) + 'px',
						bottom: 'auto',
						margin: '0',
						left: ((pos ? Math.round(pos.left) : 0) + shrunkW + 2) + 'px',
						width: (reserveW - 2) + 'px',
						height: barH + 'px',
						'line-height': barH + 'px'
					});
				}
				else
				{
					// Defer pixel positioning until visible; rely on CSS vertical centering meanwhile.
					pb.css('width', '');
					labelEl.css({ top: '', bottom: '', margin: '', left: '', width: '', height: '', 'line-height': '' });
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
		BalancedBackgrounds.ActiveStatsModule = this;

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
		host.addClass('bb-stats-module-host bb-allow-overflow');
		if (host.parent().length > 0)
		{
			host.parent().addClass('bb-allow-overflow');
			if (host.parent().parent().length > 0)
			{
				host.parent().parent().addClass('bb-allow-overflow');
			}
		}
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
			this.bbClearProjectedRefreshTimers();
			if (BalancedBackgrounds.ActiveStatsModule === this)
			{
				BalancedBackgrounds.ActiveStatsModule = null;
			}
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

	// Hook `setTalentValue` directly if defined on `CharacterScreenStatsModule.prototype`,
	// supporting both 2-arg `(_target, _value)` and 3-arg `(_target, _data, _key)` signatures.
	if (typeof CharacterScreenStatsModule.prototype.setTalentValue === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setTalentValue = CharacterScreenStatsModule.prototype.setTalentValue;
		CharacterScreenStatsModule.prototype.setTalentValue = function (_target, _arg2, _arg3)
		{
			var negVal = null;
			var rawVal = null;
			var isThreeArg = (_arg3 !== undefined && _arg2 !== null && typeof _arg2 === 'object');

			if (isThreeArg)
			{
				rawVal = _arg2[_arg3];
				var norm3 = normalizeTalentValue(rawVal);
				if (norm3 < 0)
				{
					negVal = norm3;
					_arg2[_arg3] = 1;
				}
			}
			else if (typeof _arg2 === 'number')
			{
				var norm2 = normalizeTalentValue(_arg2);
				if (norm2 < 0)
				{
					negVal = norm2;
					_arg2 = 1;
				}
			}

			var ret = BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setTalentValue.call(this, _target, _arg2, _arg3);

			if (isThreeArg && negVal !== null)
			{
				_arg2[_arg3] = rawVal;
			}

			if (negVal !== null)
			{
				applyNegativeTalentToElement(_target, negVal);
			}

			return ret;
		};
	}

	// Hook `setTalentValues` directly if defined separately from `setProgressbarValues`.
	if (typeof CharacterScreenStatsModule.prototype.setTalentValues === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setTalentValues = CharacterScreenStatsModule.prototype.setTalentValues;
		CharacterScreenStatsModule.prototype.setTalentValues = function (_data)
		{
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
						_data[entry.dataKey] = 1;
					}
				}
			}

			var ret = BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setTalentValues.call(this, _data);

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

			for (var k = 0; k < TALENT_ROW_MAP.length; ++k)
			{
				var rowEntry = TALENT_ROW_MAP[k];
				var negVal = negativeValues[rowEntry.rowKey];
				if (negVal === undefined)
				{
					continue;
				}
				var rowObj = findStatsRow(this, rowEntry);
				if (rowObj)
				{
					applyNegativeTalentToElement(rowObj, negVal);
				}
			}

			return ret;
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

		if (this.mMiddleStatsRows || this.mLeftStatsRows)
		{
			for (var k = 0; k < TALENT_ROW_MAP.length; ++k)
			{
				var rowEntry = TALENT_ROW_MAP[k];
				var rowKey = rowEntry.rowKey;
				var rowObj = findStatsRow(this, rowEntry);
				if (!rowObj)
				{
					continue;
				}

				var negVal = negativeValues[rowKey];
				if (negVal === undefined)
				{
					continue;
				}

				applyNegativeTalentToElement(rowObj, negVal);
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
						var rowMaps = [this.mLeftStatsRows, this.mMiddleStatsRows];
						for (var rm = 0; rm < rowMaps.length; ++rm)
						{
							if (!rowMaps[rm])
							{
								continue;
							}
							$.each(rowMaps[rm], function (_key, _value)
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
			}

			this.bbScheduleProjectedStatsRefresh();
		}
	};

	// Re-sync projected stat label alignment whenever the Character Screen becomes visible
	// (e.g. opening the roster right after hiring a brother in town while the panel was hidden).
	if (typeof CharacterScreen !== 'undefined' && CharacterScreen.prototype && typeof CharacterScreen.prototype.show === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreen_show = CharacterScreen.prototype.show;
		CharacterScreen.prototype.show = function (_data)
		{
			BalancedBackgrounds.Hooks.CharacterScreen_show.call(this, _data);
			if (BalancedBackgrounds.ActiveStatsModule)
			{
				BalancedBackgrounds.ActiveStatsModule.bbScheduleProjectedStatsRefresh();
			}
		};
	}

	if (typeof CharacterScreenStatsModule.prototype.show === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreenStatsModule_show = CharacterScreenStatsModule.prototype.show;
		CharacterScreenStatsModule.prototype.show = function ()
		{
			BalancedBackgrounds.Hooks.CharacterScreenStatsModule_show.call(this);
			this.bbScheduleProjectedStatsRefresh();
		};
	}

	// Pass the selected brother's entityId to the Dismiss button tooltip so `tooltip_events.nut`
	// can show whether dismissing this specific brother grants the Level 4+ `BrosHired` refund.
	if (typeof CharacterScreenLeftPanelHeaderModule !== 'undefined' && CharacterScreenLeftPanelHeaderModule.prototype && typeof CharacterScreenLeftPanelHeaderModule.prototype.updateControls === 'function')
	{
		BalancedBackgrounds.Hooks.CharacterScreenLeftPanelHeaderModule_updateControls = CharacterScreenLeftPanelHeaderModule.prototype.updateControls;
		CharacterScreenLeftPanelHeaderModule.prototype.updateControls = function (_data)
		{
			BalancedBackgrounds.Hooks.CharacterScreenLeftPanelHeaderModule_updateControls.call(this, _data);

			if (this.mDismissButton && this.mDismissButton.length > 0 && _data && _data['id'] !== undefined && typeof this.mDismissButton.bindTooltip === 'function')
			{
				var dismissTooltipId = (typeof TooltipIdentifier !== 'undefined'
					&& TooltipIdentifier.CharacterScreen
					&& TooltipIdentifier.CharacterScreen.LeftPanelHeaderModule
					&& TooltipIdentifier.CharacterScreen.LeftPanelHeaderModule.Dismiss)
					? TooltipIdentifier.CharacterScreen.LeftPanelHeaderModule.Dismiss
					: 'character-screen.left-panel-header-module.Dismiss';

				this.mDismissButton.unbindTooltip();
				this.mDismissButton.bindTooltip({
					contentType: 'ui-element',
					elementId: dismissTooltipId,
					entityId: _data['id']
				});
			}
		};
	}
})();
