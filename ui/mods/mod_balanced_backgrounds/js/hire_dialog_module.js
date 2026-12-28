/* =========================================================================================
 * Balanced Backgrounds - Town Hire Dialog Frontend Hook (`WorldTownScreenHireDialogModule`)
 * =========================================================================================
 * 1. Adds an "Include Equipment" checkbox (checked by default) on the right side of the
 *    Town Hire Screen footer:
 *      - Checked   : displays and charges `FullMoneyCost` (base signing cost + 20%-off gear).
 *      - Unchecked : displays and charges `NoEquipMoneyCost` (base signing cost only) and
 *        routes hiring to `onHireRosterEntryWithoutEquipment`.
 * 2. Adds a "Bros Hired: N" indicator on the left side of the Town Hire Screen footer
 *    (with a detailed tooltip) so the player clearly sees how total run-wide hires drive
 *    the scaling signing cost.
 * 3. Live-refreshes every remaining recruit's `FullMoneyCost`, `NoEquipMoneyCost`, and
 *    `TryoutCost` immediately after hiring a brother in the same town visit.
 * ========================================================================================= */

var BalancedBackgrounds = window.BalancedBackgrounds || { Hooks: {} };
window.BalancedBackgrounds = BalancedBackgrounds;
if (BalancedBackgrounds.CleverRecruiterWarningShown === undefined)
{
	BalancedBackgrounds.CleverRecruiterWarningShown = false;
}

WorldTownScreenHireDialogModule.prototype.mIncludeEquipment = true;
WorldTownScreenHireDialogModule.prototype.mIncludeEquipmentContainer = null;
WorldTownScreenHireDialogModule.prototype.mIncludeEquipmentCheckbox = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredContainer = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredLabel = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredCount = 0;
WorldTownScreenHireDialogModule.prototype.mNextBaseHiringCost = 400;
WorldTownScreenHireDialogModule.prototype.mBBDetailsAffinityBox = null;
WorldTownScreenHireDialogModule.prototype.mBBPerkGroupsAffinityBox = null;
WorldTownScreenHireDialogModule.prototype.mBBCleverRecruiterPopup = null;

// Show a once-per-play-session warning popup if Clever Recruiter is installed.
WorldTownScreenHireDialogModule.prototype.bbMaybeShowCleverRecruiterWarning = function (_data)
{
	if (BalancedBackgrounds.CleverRecruiterWarningShown)
	{
		return;
	}

	var hasCR = (_data && _data.HasCleverRecruiter === true)
		|| (typeof window.CleverRecruiter !== 'undefined');
	if (!hasCR)
	{
		return;
	}

	BalancedBackgrounds.CleverRecruiterWarningShown = true;

	var self = this;
	var host = $('.world-town-screen');
	if (!host || host.length === 0)
	{
		host = this.mContainer;
	}
	if (!host || host.length === 0 || typeof host.createPopupDialog !== 'function')
	{
		return;
	}

	if (this.mBBCleverRecruiterPopup !== null)
	{
		this.mBBCleverRecruiterPopup.destroyPopupDialog();
		this.mBBCleverRecruiterPopup = null;
	}

	this.mBBCleverRecruiterPopup = host.createPopupDialog(
		'Balanced Backgrounds',
		null,
		null,
		'bb-clever-recruiter-warning-popup'
	);

	this.mBBCleverRecruiterPopup.addPopupDialogOkButton(function (_dialog)
	{
		self.mBBCleverRecruiterPopup = null;
		_dialog.destroyPopupDialog();
	});

	var content = $('<div class="bb-cr-warning-content"/>');
	content.append(
		$('<div class="text-font-medium font-color-description bb-cr-warning-text"/>').html(
			'<b>Clever Recruiter</b> is currently enabled.<br/><br/>' +
			'<b>Balanced Backgrounds</b> is best used <b>without Clever Recruiter</b> — every background already has guaranteed Favored stats (shown on the hiring screen) and tryouts are intended to reveal perks and traits only.'
		)
	);
	this.mBBCleverRecruiterPopup.addPopupDialogContent(content);
};

BalancedBackgrounds.HireAffinityMeta = [
	{ key: 'MeleeSkill',    label: 'MAtk', icon: 'ui/icons/melee_skill.png' },
	{ key: 'MeleeDefense',  label: 'MDef', icon: 'ui/icons/melee_defense.png' },
	{ key: 'RangedSkill',   label: 'RAtk', icon: 'ui/icons/ranged_skill.png' },
	{ key: 'Hitpoints',     label: 'HP',   icon: 'ui/icons/health.png' },
	{ key: 'Stamina',       label: 'Fat',  icon: 'ui/icons/fatigue.png' },
	{ key: 'Bravery',       label: 'Res',  icon: 'ui/icons/bravery.png' },
	{ key: 'Initiative',    label: 'Ini',  icon: 'ui/icons/initiative.png' },
	{ key: 'RangedDefense', label: 'RDef', icon: 'ui/icons/ranged_defense.png' }
];

// Build HTML for a recruit's Favored / Disfavored background affinity summary.
WorldTownScreenHireDialogModule.prototype.bbBuildAffinitySummaryHTML = function (_entry)
{
	if (!_entry || !_entry.BB_BackgroundAffinities)
	{
		return '';
	}

	var aff = _entry.BB_BackgroundAffinities;
	if (aff.IsAllArounder)
	{
		return '<div class="bb-hire-aff-allaround text-font-small">All-Arounder</div>' +
			'<div class="bb-hire-aff-sub text-font-very-small">Elevated stats</div>';
	}

	var meta = BalancedBackgrounds.HireAffinityMeta;
	var favored = [];
	var disfavored = [];

	for (var i = 0; i < meta.length; ++i)
	{
		var item = meta[i];
		var val = aff[item.key];
		if (typeof val === 'number' && val > 0)
		{
			favored.push({ item: item, val: val });
		}
		else if (typeof val === 'number' && val < 0)
		{
			disfavored.push({ item: item, val: val });
		}
	}

	if (favored.length === 0 && disfavored.length === 0)
	{
		return '';
	}

	// Sort Highly Favored (+2) ahead of Favored (+1), and Highly Disfavored (-2) ahead of (-1).
	favored.sort(function (a, b) { return b.val - a.val; });
	disfavored.sort(function (a, b) { return a.val - b.val; });

	var combined = favored.concat(disfavored);
	var html = '';
	for (var j = 0; j < combined.length; ++j)
	{
		var row = combined[j];
		var isPos = row.val > 0;
		var cls = isPos ? 'is-favored' : 'is-disfavored';
		var tIdx = isPos ? (row.val >= 2 ? 2 : 1) : (row.val <= -2 ? -2 : -1);
		html += '<div class="bb-hire-aff-row ' + cls + '">'
			+ '<img class="bb-hire-aff-stat-icon" src="' + Path.GFX + row.item.icon + '"/>'
			+ '<span class="bb-hire-aff-label">' + row.item.label + '</span>'
			+ '<img class="bb-hire-aff-talent-icon" src="' + Path.GFX + 'ui/icons/talent_' + tIdx + '.png"/>'
			+ '</div>';
	}

	if (typeof aff.MaxRandom === 'number' && aff.MaxRandom > 0)
	{
		var minR = typeof aff.MinRandom === 'number' ? aff.MinRandom : aff.MaxRandom;
		var randTxt = (minR === aff.MaxRandom) ? ('+' + minR + ' random') : ('+' + minR + '-' + aff.MaxRandom + ' random');
		html += '<div class="bb-hire-aff-row is-random">'
			+ '<span class="bb-hire-aff-random-label">' + randTxt + '</span>'
			+ '<img class="bb-hire-aff-talent-icon" src="' + Path.GFX + 'ui/icons/talent_1.png"/>'
			+ '</div>';
	}

	return html;
};

// Horizontally center the character-view stat summary box directly beneath the portrait.
WorldTownScreenHireDialogModule.prototype.bbAlignAffinityBoxToPortrait = function ()
{
	if (!this.mBBDetailsAffinityBox || this.mBBDetailsAffinityBox.length === 0)
	{
		return;
	}

	var img = this.mDetailsPanel ? this.mDetailsPanel.CharacterImage : null;
	var host = this.mBBDetailsAffinityBox.parent();
	if (!img || img.length === 0 || !host || host.length === 0)
	{
		return;
	}

	var hostOff = host.offset();
	var imgOff = img.offset();
	var imgW = img.outerWidth();
	var boxW = this.mBBDetailsAffinityBox.outerWidth();
	if (hostOff && imgOff && imgW > 20 && boxW > 20)
	{
		var centerX = (imgOff.left - hostOff.left) + (imgW * 0.5);
		var leftPx = Math.max(4, Math.round(centerX - (boxW * 0.5)));
		this.mBBDetailsAffinityBox.css('left', leftPx + 'px');
	}
};

// Render the Favored / Disfavored summary under the recruit portrait AND on the left of
// Reforged's Perk Groups tryout screen.
WorldTownScreenHireDialogModule.prototype.bbUpdateDetailsAffinitySummary = function (_entry)
{
	var html = this.bbBuildAffinitySummaryHTML(_entry);
	var boxes = [this.mBBDetailsAffinityBox, this.mBBPerkGroupsAffinityBox];

	for (var i = 0; i < boxes.length; ++i)
	{
		var box = boxes[i];
		if (!box || box.length === 0)
		{
			continue;
		}
		box.empty();
		if (html.length > 0)
		{
			box.html(html);
			box.show();
		}
		else
		{
			box.hide();
		}
	}

	if (html.length > 0)
	{
		this.bbAlignAffinityBoxToPortrait();
		var self = this;
		if (this.mDetailsPanel && this.mDetailsPanel.CharacterImage && this.mDetailsPanel.CharacterImage.length > 0)
		{
			this.mDetailsPanel.CharacterImage.off('load.bbAffAlign').one('load.bbAffAlign', function ()
			{
				self.bbAlignAffinityBoxToPortrait();
			});
		}
	}
};

// Format crown amounts with thousands separators using Battle Brothers' Helper when present.
WorldTownScreenHireDialogModule.prototype.bbFormatMoney = function (_value)
{
	if (typeof Helper !== 'undefined' && Helper !== null && typeof Helper.numberWithCommas === 'function')
	{
		return Helper.numberWithCommas(_value);
	}
	return '' + _value;
};

// Update the "Bros Hired: N" footer badge text.
WorldTownScreenHireDialogModule.prototype.bbUpdateBrosHiredDisplay = function (_brosHired, _nextBaseCost)
{
	if (typeof _brosHired === 'number')
	{
		this.mBrosHiredCount = _brosHired;
	}
	if (typeof _nextBaseCost === 'number')
	{
		this.mNextBaseHiringCost = _nextBaseCost;
	}

	if (this.mBrosHiredLabel !== null && this.mBrosHiredLabel.length > 0)
	{
		this.mBrosHiredLabel.html('Bros Hired: <span class="bb-bros-hired-count">' + this.mBrosHiredCount + '</span>');
	}
};

// Apply refreshed per-recruit costs returned by the backend after hiring a brother.
WorldTownScreenHireDialogModule.prototype.bbApplyUpdatedRosterCosts = function (_data)
{
	if (!_data)
	{
		return;
	}

	if (typeof _data.BrosHired === 'number' || typeof _data.NextBaseHiringCost === 'number')
	{
		this.bbUpdateBrosHiredDisplay(_data.BrosHired, _data.NextBaseHiringCost);
	}

	var costMap = _data.RosterCosts;
	if (!costMap)
	{
		return;
	}

	if (this.mRoster && this.mRoster.length)
	{
		for (var i = 0; i < this.mRoster.length; ++i)
		{
			var entry = this.mRoster[i];
			if (!entry)
			{
				continue;
			}
			var updated = costMap[entry['ID']] || costMap['' + entry['ID']];
			if (updated)
			{
				entry['FullMoneyCost'] = updated.FullMoneyCost;
				entry['NoEquipMoneyCost'] = updated.NoEquipMoneyCost;
				if (typeof updated.TryoutCost === 'number')
				{
					entry['TryoutCost'] = updated.TryoutCost;
				}
				this.bbApplyEquipmentCostModeToEntry(entry);
			}
		}
	}

	if (this.mListScrollContainer)
	{
		var self = this;
		this.mListScrollContainer.children().each(function ()
		{
			var row = $(this);
			var listEntry = row.hasClass('list-entry') ? row : row.find('.list-entry:first');
			var entry = listEntry.length > 0 ? listEntry.data('entry') : row.data('entry');
			if (!entry)
			{
				return;
			}
			var updated = costMap[entry['ID']] || costMap['' + entry['ID']];
			if (updated)
			{
				entry['FullMoneyCost'] = updated.FullMoneyCost;
				entry['NoEquipMoneyCost'] = updated.NoEquipMoneyCost;
				if (typeof updated.TryoutCost === 'number')
				{
					entry['TryoutCost'] = updated.TryoutCost;
				}
				self.bbApplyEquipmentCostModeToEntry(entry);
			}
		});
	}
};

// Synchronize `_entry.InitialMoneyCost` with the active "Include Equipment" toggle state.
WorldTownScreenHireDialogModule.prototype.bbApplyEquipmentCostModeToEntry = function (_entry)
{
	if (_entry === null || _entry === undefined)
	{
		return;
	}

	if (_entry['FullMoneyCost'] === undefined)
	{
		_entry['FullMoneyCost'] = _entry['InitialMoneyCost'];
	}

	if (_entry['NoEquipMoneyCost'] === undefined)
	{
		_entry['NoEquipMoneyCost'] = _entry['FullMoneyCost'];
	}

	_entry['InitialMoneyCost'] = this.mIncludeEquipment ? _entry['FullMoneyCost'] : _entry['NoEquipMoneyCost'];
};

// Handle user clicks on the "Include Equipment" checkbox and refresh all displayed prices.
WorldTownScreenHireDialogModule.prototype.onIncludeEquipmentToggled = function (_checked)
{
	this.mIncludeEquipment = !!_checked;
	this.updateListEntryValues();
	this.updateDetailsPanel(this.mSelectedEntry);
};

// Inject the "Bros Hired: N" indicator and "Include Equipment" checkbox when creating the Hire Dialog DOM.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_createDIV = WorldTownScreenHireDialogModule.prototype.createDIV;
WorldTownScreenHireDialogModule.prototype.createDIV = function (_parentDiv)
{
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_createDIV.call(this, _parentDiv);

	var self = this;
	this.mIncludeEquipment = true;

	var footerContainer = null;
	if (this.mDialogContainer !== null && typeof this.mDialogContainer.findDialogFooterContainer === 'function')
	{
		footerContainer = this.mDialogContainer.findDialogFooterContainer();
	}
	if ((footerContainer === null || footerContainer.length === 0) && this.mDetailsPanel && this.mDetailsPanel.Container)
	{
		footerContainer = this.mDetailsPanel.Container;
	}

	if (footerContainer !== null && footerContainer.length > 0)
	{
		// Footer Left: "Bros Hired: N" counter explaining scaling signing costs.
		this.mBrosHiredContainer = $('<div class="bb-bros-hired-container"/>');
		var brosIcon = $('<img class="bb-bros-hired-icon"/>').attr('src', Path.GFX + 'ui/icons/asset_brothers.png');
		this.mBrosHiredLabel = $('<div class="text-font-normal font-color-subtitle bb-bros-hired-label">Bros Hired: <span class="bb-bros-hired-count">' + this.mBrosHiredCount + '</span></div>');
		this.mBrosHiredContainer.append(brosIcon);
		this.mBrosHiredContainer.append(this.mBrosHiredLabel);
		footerContainer.append(this.mBrosHiredContainer);

		if (typeof this.mBrosHiredContainer.bindTooltip === 'function')
		{
			this.mBrosHiredContainer.bindTooltip({
				contentType: 'ui-element',
				elementId: 'world-town-screen.hire-dialog-module.BrosHiredCounter'
			});
		}

		// Footer Right: "Include Equipment" checkbox.
		this.mIncludeEquipmentContainer = $('<div class="bb-include-equipment-container"/>');
		this.mIncludeEquipmentCheckbox = $('<input type="checkbox" class="bb-include-equipment-checkbox" id="cb-bb-include-equipment" checked="checked"/>');
		var label = $('<label class="text-font-normal font-color-subtitle bb-include-equipment-label" for="cb-bb-include-equipment">Include Equipment</label>');

		this.mIncludeEquipmentContainer.append(this.mIncludeEquipmentCheckbox);
		this.mIncludeEquipmentContainer.append(label);
		footerContainer.append(this.mIncludeEquipmentContainer);

		if (typeof this.mIncludeEquipmentCheckbox.iCheck === 'function')
		{
			this.mIncludeEquipmentCheckbox.iCheck({
				checkboxClass: 'icheckbox_flat-orange',
				radioClass: 'iradio_flat-orange',
				increaseArea: '30%'
			});

			this.mIncludeEquipmentCheckbox.on('ifChecked ifUnchecked', null, this, function (_event)
			{
				self.onIncludeEquipmentToggled(_event.type === 'ifChecked');
			});
		}
		else
		{
			this.mIncludeEquipmentCheckbox.on('change', function ()
			{
				self.onIncludeEquipmentToggled(self.mIncludeEquipmentCheckbox.prop('checked') === true);
			});
		}

		if (typeof this.mIncludeEquipmentContainer.bindTooltip === 'function')
		{
			this.mIncludeEquipmentContainer.bindTooltip({
				contentType: 'ui-element',
				elementId: 'world-town-screen.hire-dialog-module.IncludeEquipmentCheckbox'
			});
		}
	}

	// Mount the Favored/Disfavored summary box inside `.is-character-container`, positioned
	// cleanly beneath the portrait on the left (so Reforged's Perk/PerkGroup toggle hides it).
	if (this.mDetailsPanel && this.mDetailsPanel.Container)
	{
		var charContainer = this.mDetailsPanel.Container.find('.is-character-container:first');
		var mountHost = charContainer.length > 0 ? charContainer : this.mDetailsPanel.Container;

		if (mountHost.css('position') === 'static')
		{
			mountHost.css('position', 'relative');
		}

		this.mBBDetailsAffinityBox = $('<div class="bb-hire-affinity-summary"/>');
		this.mBBDetailsAffinityBox.hide();
		mountHost.append(this.mBBDetailsAffinityBox);

		// Also mount the stat overview on the left side of Reforged's Perk Groups tryout view
		// and shift/shrink the Perk Groups element to the right to make room for it.
		var perkGroupsHost = this.mDetailsPanel.CharacterBackgroundPerkGroupsContainer;
		if (!perkGroupsHost || perkGroupsHost.length === 0)
		{
			perkGroupsHost = this.mDetailsPanel.Container.find('.hire-screen-perkgroups-container:first');
		}
		if (perkGroupsHost && perkGroupsHost.length > 0)
		{
			perkGroupsHost.addClass('bb-perkgroups-with-stats');
			this.mBBPerkGroupsAffinityBox = $('<div class="bb-hire-affinity-summary bb-perkgroups-affinity-summary"/>');
			this.mBBPerkGroupsAffinityBox.hide();
			perkGroupsHost.append(this.mBBPerkGroupsAffinityBox);
		}
	}
};

// Clean up footer controls and tooltips when destroying the Hire Dialog.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_destroyDIV = WorldTownScreenHireDialogModule.prototype.destroyDIV;
WorldTownScreenHireDialogModule.prototype.destroyDIV = function ()
{
	if (this.mBrosHiredContainer !== null)
	{
		if (typeof this.mBrosHiredContainer.unbindTooltip === 'function')
		{
			this.mBrosHiredContainer.unbindTooltip();
		}
		this.mBrosHiredContainer.remove();
		this.mBrosHiredContainer = null;
	}
	this.mBrosHiredLabel = null;

	if (this.mIncludeEquipmentContainer !== null)
	{
		if (typeof this.mIncludeEquipmentContainer.unbindTooltip === 'function')
		{
			this.mIncludeEquipmentContainer.unbindTooltip();
		}
		this.mIncludeEquipmentContainer.remove();
		this.mIncludeEquipmentContainer = null;
	}
	this.mIncludeEquipmentCheckbox = null;

	if (this.mBBDetailsAffinityBox !== null)
	{
		this.mBBDetailsAffinityBox.remove();
		this.mBBDetailsAffinityBox = null;
	}

	if (this.mBBPerkGroupsAffinityBox !== null)
	{
		this.mBBPerkGroupsAffinityBox.remove();
		this.mBBPerkGroupsAffinityBox = null;
	}

	if (this.mBBCleverRecruiterPopup !== null)
	{
		this.mBBCleverRecruiterPopup.destroyPopupDialog();
		this.mBBCleverRecruiterPopup = null;
	}

	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_destroyDIV.call(this);
};

// Extract live `BrosHired`, `NextBaseHiringCost`, and `HasCleverRecruiter` from either
// the full `queryHireInformation()` payload, a `Roster` array, or an individual recruit entry.
WorldTownScreenHireDialogModule.prototype.bbSyncMetaFromPayload = function (_data)
{
	if (!_data)
	{
		return;
	}

	var brosHired = undefined;
	var nextBaseCost = undefined;
	var hasCR = undefined;

	if (typeof _data.BrosHired === 'number')
	{
		brosHired = _data.BrosHired;
		nextBaseCost = _data.NextBaseHiringCost;
		hasCR = _data.HasCleverRecruiter;
	}
	else if (typeof _data.BB_BrosHired === 'number')
	{
		brosHired = _data.BB_BrosHired;
		nextBaseCost = _data.BB_NextBaseHiringCost;
		hasCR = _data.BB_HasCleverRecruiter;
	}
	else
	{
		var arr = $.isArray(_data) ? _data : (_data.Roster && $.isArray(_data.Roster) ? _data.Roster : null);
		if (arr && arr.length > 0 && arr[0])
		{
			if (typeof arr[0].BB_BrosHired === 'number')
			{
				brosHired = arr[0].BB_BrosHired;
				nextBaseCost = arr[0].BB_NextBaseHiringCost;
				hasCR = arr[0].BB_HasCleverRecruiter;
			}
		}
	}

	if (typeof brosHired === 'number' || typeof nextBaseCost === 'number')
	{
		this.bbUpdateBrosHiredDisplay(brosHired, nextBaseCost);
	}

	if (hasCR === true)
	{
		this.bbMaybeShowCleverRecruiterWarning({ HasCleverRecruiter: true });
	}
};

// Capture `BrosHired` and `NextBaseHiringCost` at the WorldTownScreen `showHireDialog` boundary
// (Vanilla passes `_data.Roster` rather than `_data` into `mHireDialogModule.loadFromData`).
if (typeof WorldTownScreen !== 'undefined' && WorldTownScreen.prototype && typeof WorldTownScreen.prototype.showHireDialog === 'function')
{
	BalancedBackgrounds.Hooks.WorldTownScreen_showHireDialog = WorldTownScreen.prototype.showHireDialog;
	WorldTownScreen.prototype.showHireDialog = function (_data)
	{
		BalancedBackgrounds.Hooks.WorldTownScreen_showHireDialog.call(this, _data);
		if (this.mHireDialogModule && typeof this.mHireDialogModule.bbSyncMetaFromPayload === 'function')
		{
			this.mHireDialogModule.bbSyncMetaFromPayload(_data);
			this.mHireDialogModule.bbMaybeShowCleverRecruiterWarning(_data);
		}
	};
}

// Capture `BrosHired` and `NextBaseHiringCost` whenever the Hire Dialog loads roster data.
if (typeof WorldTownScreenHireDialogModule.prototype.loadFromData === 'function')
{
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_loadFromData = WorldTownScreenHireDialogModule.prototype.loadFromData;
	WorldTownScreenHireDialogModule.prototype.loadFromData = function (_data)
	{
		this.bbSyncMetaFromPayload(_data);
		BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_loadFromData.call(this, _data);
		this.bbSyncMetaFromPayload(_data);
		this.bbMaybeShowCleverRecruiterWarning(_data);
	};
}

// Apply the active price mode before rendering a recruit card and cache its upfront price element.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_addListEntry = WorldTownScreenHireDialogModule.prototype.addListEntry;
WorldTownScreenHireDialogModule.prototype.addListEntry = function (_data)
{
	this.bbSyncMetaFromPayload(_data);
	this.bbApplyEquipmentCostModeToEntry(_data);
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_addListEntry.call(this, _data);

	if (!this.mListScrollContainer)
	{
		return;
	}

	var lastRow = this.mListScrollContainer.children().last();
	if (!lastRow || lastRow.length === 0)
	{
		return;
	}

	var priceLabel = lastRow.find('img[src*="money.png"]:not([src*="daily"])').parent().find('.label:first');
	if (!priceLabel || priceLabel.length === 0)
	{
		var expectedFormatted = this.bbFormatMoney(_data['InitialMoneyCost']);
		var expectedRaw = '' + _data['InitialMoneyCost'];
		lastRow.find('*').each(function ()
		{
			var el = $(this);
			if (el.children().length === 0)
			{
				var txt = $.trim(el.text());
				if (txt === expectedFormatted || txt === expectedRaw)
				{
					priceLabel = el;
					return false;
				}
			}
		});
	}

	if (priceLabel && priceLabel.length > 0)
	{
		lastRow.data('bb-price-label', priceLabel);
	}
};

// Refresh upfront crown labels on every roster card whenever money, BrosHired, or the gear toggle changes.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateListEntryValues = WorldTownScreenHireDialogModule.prototype.updateListEntryValues;
WorldTownScreenHireDialogModule.prototype.updateListEntryValues = function ()
{
	var self = this;

	if (this.mRoster && this.mRoster.length)
	{
		for (var i = 0; i < this.mRoster.length; ++i)
		{
			this.bbApplyEquipmentCostModeToEntry(this.mRoster[i]);
		}
	}

	if (this.mListScrollContainer)
	{
		this.mListScrollContainer.children().each(function ()
		{
			var row = $(this);
			var listEntry = row.hasClass('list-entry') ? row : row.find('.list-entry:first');
			var entry = listEntry.length > 0 ? listEntry.data('entry') : row.data('entry');
			if (entry)
			{
				self.bbApplyEquipmentCostModeToEntry(entry);
				var priceLabel = row.data('bb-price-label');
				if (priceLabel && priceLabel.length > 0)
				{
					priceLabel.html(self.bbFormatMoney(entry['InitialMoneyCost']));
				}
			}
		});
	}

	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateListEntryValues.call(this);
};

// Ensure the selected recruit's entry reflects the active price mode before updating details,
// and refresh the Favored/Disfavored summary under their portrait.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateDetailsPanel = WorldTownScreenHireDialogModule.prototype.updateDetailsPanel;
WorldTownScreenHireDialogModule.prototype.updateDetailsPanel = function (_element)
{
	var entry = null;
	if (_element !== null && _element !== undefined && _element.length > 0)
	{
		entry = _element.data('entry');
		this.bbApplyEquipmentCostModeToEntry(entry);
	}

	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateDetailsPanel.call(this, _element);
	this.bbUpdateDetailsAffinitySummary(entry);
};

// Route backend hire calls and refresh BrosHired + remaining recruit prices live after each hire.
if (typeof WorldTownScreenHireDialogModule.prototype.notifyBackendHireRosterEntry === 'function')
{
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_notifyBackendHireRosterEntry = WorldTownScreenHireDialogModule.prototype.notifyBackendHireRosterEntry;
	WorldTownScreenHireDialogModule.prototype.notifyBackendHireRosterEntry = function (_entryID, _callback)
	{
		var self = this;
		var wrappedCallback = function (_data)
		{
			if (_data !== null && _data !== undefined && _data.Result === 0)
			{
				self.bbApplyUpdatedRosterCosts(_data);
			}
			if (typeof _callback === 'function')
			{
				_callback(_data);
			}
			if (_data !== null && _data !== undefined && _data.Result === 0)
			{
				self.updateListEntryValues();
				self.updateDetailsPanel(self.mSelectedEntry);
			}
		};

		if (!this.mIncludeEquipment)
		{
			SQ.call(this.mSQHandle, 'onHireRosterEntryWithoutEquipment', _entryID, wrappedCallback);
			return;
		}

		BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_notifyBackendHireRosterEntry.call(this, _entryID, wrappedCallback);
	};
}
else
{
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_hireRosterEntry = WorldTownScreenHireDialogModule.prototype.hireRosterEntry;
	WorldTownScreenHireDialogModule.prototype.hireRosterEntry = function (_entryID)
	{
		var self = this;
		var method = this.mIncludeEquipment ? 'onHireRosterEntry' : 'onHireRosterEntryWithoutEquipment';

		SQ.call(this.mSQHandle, method, _entryID, function (_data)
		{
			if (_data === null || _data.Result !== 0)
			{
				return;
			}

			for (var i = 0; i < self.mRoster.length; ++i)
			{
				if (self.mRoster[i]['ID'] == _entryID)
				{
					self.removeRosterEntry({ item: self.mRoster[i], index: i });
					break;
				}
			}

			self.bbApplyUpdatedRosterCosts(_data);
			self.mParent.loadAssetData(_data.Assets);
			self.updateListEntryValues();
			self.updateDetailsPanel(self.mSelectedEntry);
		});
	};
}
