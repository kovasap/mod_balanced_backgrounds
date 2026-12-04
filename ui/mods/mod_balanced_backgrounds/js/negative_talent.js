/* =========================================================================================
 * Balanced Backgrounds - Negative Talent (Red X / XX) Character Screen Hook
 * =========================================================================================
 * Displays native PNG icons (`gfx/ui/icons/talent_-1.png` for single red X and
 * `gfx/ui/icons/talent_-2.png` for double red XX) in the Character Screen talent slot
 * whenever an attribute has a negative talent (`-1` or `-2`).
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
				if (!rowObj)
				{
					continue;
				}

				var talentImg = findTalentImage(rowObj);
				if (!talentImg || talentImg.length === 0)
				{
					continue;
				}

				var negVal = negativeValues[rowKey];
				if (negVal !== undefined)
				{
					var iconIdx = negVal <= -2 ? -2 : -1;
					talentImg.attr('src', Path.GFX + 'ui/icons/talent_' + iconIdx + '.png');
					talentImg.addClass('bb-negative-talent-img');
					talentImg.show();
				}
				else
				{
					talentImg.removeClass('bb-negative-talent-img');
				}
			}

			// In standalone Vanilla (without Reforged), include entityId on attribute row
			// tooltip bindings so tooltip_events can append the expected level-up breakdown.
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
