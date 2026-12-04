/* =========================================================================================
 * Balanced Backgrounds - Negative Talent (Red Minus Sign) Character Screen Hook
 * =========================================================================================
 * Renders a crisp red minus sign in the Character Screen talent slot whenever an attribute
 * has a negative (`-1`) talent, while safely masking `< 0` values as `0` during Vanilla's
 * `setProgressbarValues` call so the engine never requests a nonexistent `talent_-1.png`.
 * ========================================================================================= */

var BalancedBackgrounds = window.BalancedBackgrounds || { Hooks: {} };
window.BalancedBackgrounds = BalancedBackgrounds;

(function ()
{
	if (typeof CharacterScreenStatsModule === 'undefined' || !CharacterScreenStatsModule.prototype)
	{
		return;
	}

	var TALENT_ROW_MAP = [
		{ rowKey: 'Hitpoints',    dataKey: 'hitpointsTalent' },
		{ rowKey: 'Fatigue',      dataKey: 'fatigueTalent' },
		{ rowKey: 'Bravery',      dataKey: 'braveryTalent' },
		{ rowKey: 'Initiative',   dataKey: 'initiativeTalent' },
		{ rowKey: 'MeleeSkill',   dataKey: 'meleeSkillTalent' },
		{ rowKey: 'RangeSkill',   dataKey: 'rangeSkillTalent' },
		{ rowKey: 'MeleeDefense', dataKey: 'meleeDefenseTalent' },
		{ rowKey: 'RangeDefense', dataKey: 'rangeDefenseTalent' }
	];

	function findTalentImage(_rowObj)
	{
		if (!_rowObj)
		{
			return null;
		}

		if (_rowObj.Talent && _rowObj.Talent.length > 0)
		{
			return _rowObj.Talent;
		}

		if (_rowObj.Row && _rowObj.Row.length > 0)
		{
			var img = _rowObj.Row.find('img[src*="talent"]').first();
			if (img && img.length > 0)
			{
				return img;
			}
		}

		return null;
	}

	function setRowNegativeBadge(_rowObj, _isNegative)
	{
		var talentImg = findTalentImage(_rowObj);
		if (!talentImg || talentImg.length === 0)
		{
			return;
		}

		var host = talentImg.parent();
		if (!host || host.length === 0)
		{
			return;
		}

		var badge = _rowObj._bbNegTalentBadge;
		if (!badge || badge.length === 0 || badge.parent()[0] !== host[0])
		{
			badge = host.children('.bb-negative-talent:first');
			if (badge.length === 0)
			{
				badge = $('<div class="bb-negative-talent"><div class="bb-negative-talent-bar"></div></div>');
				badge.hide();
				host.append(badge);
			}
			_rowObj._bbNegTalentBadge = badge;
		}

		if (_isNegative)
		{
			if (host.css('position') === 'static')
			{
				host.addClass('bb-negative-talent-host');
			}

			talentImg.addClass('bb-talent-hidden');

			// If the talent image shares its parent with other siblings (e.g. icon/progressbar),
			// align the overlay box directly over the talent image; otherwise fill its wrapper cell.
			if (host.children(':not(.bb-negative-talent)').length > 1)
			{
				var pos = talentImg.position();
				var w = talentImg.outerWidth();
				var h = talentImg.outerHeight();
				if (pos && w > 0 && h > 0)
				{
					badge.css({
						top: pos.top + 'px',
						left: pos.left + 'px',
						width: w + 'px',
						height: h + 'px'
					});
				}
			}
			else
			{
				badge.css({
					top: '0',
					left: '0',
					width: '100%',
					height: '100%'
				});
			}

			badge.show();
		}
		else
		{
			talentImg.removeClass('bb-talent-hidden');
			badge.hide();
		}
	}

	BalancedBackgrounds.Hooks.CharacterScreenStatsModule_setProgressbarValues = CharacterScreenStatsModule.prototype.setProgressbarValues;
	CharacterScreenStatsModule.prototype.setProgressbarValues = function (_data)
	{
		var negativeValues = {};

		if (_data !== null && _data !== undefined)
		{
			for (var i = 0; i < TALENT_ROW_MAP.length; ++i)
			{
				var entry = TALENT_ROW_MAP[i];
				var val = _data[entry.dataKey];
				if (typeof val === 'number' && val < 0)
				{
					negativeValues[entry.rowKey] = val;
					_data[entry.dataKey] = 0;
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
					_data[item.dataKey] = negativeValues[item.rowKey];
				}
			}
		}

		if (this.mMiddleStatsRows)
		{
			for (var k = 0; k < TALENT_ROW_MAP.length; ++k)
			{
				var rowKey = TALENT_ROW_MAP[k].rowKey;
				var rowObj = this.mMiddleStatsRows[rowKey];
				if (rowObj)
				{
					setRowNegativeBadge(rowObj, negativeValues[rowKey] !== undefined);
				}
			}

			// In standalone Vanilla (without Reforged), include entityId on attribute row
			// tooltip bindings so tooltip_events can append the negative talent breakdown.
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
		}
	};
})();
