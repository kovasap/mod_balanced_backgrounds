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

WorldTownScreenHireDialogModule.prototype.mIncludeEquipment = true;
WorldTownScreenHireDialogModule.prototype.mIncludeEquipmentContainer = null;
WorldTownScreenHireDialogModule.prototype.mIncludeEquipmentCheckbox = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredContainer = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredLabel = null;
WorldTownScreenHireDialogModule.prototype.mBrosHiredCount = 0;
WorldTownScreenHireDialogModule.prototype.mNextBaseHiringCost = 500;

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
		this.mBrosHiredLabel = $('<div class="text-font-normal font-color-subtitle bb-bros-hired-label">Bros Hired: <span class="bb-bros-hired-count">0</span></div>');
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

	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_destroyDIV.call(this);
};

// Capture `BrosHired` and `NextBaseHiringCost` whenever the Hire Dialog loads roster data.
if (typeof WorldTownScreenHireDialogModule.prototype.loadFromData === 'function')
{
	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_loadFromData = WorldTownScreenHireDialogModule.prototype.loadFromData;
	WorldTownScreenHireDialogModule.prototype.loadFromData = function (_data)
	{
		if (_data)
		{
			this.bbUpdateBrosHiredDisplay(_data.BrosHired, _data.NextBaseHiringCost);
		}
		BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_loadFromData.call(this, _data);
	};
}

// Apply the active price mode before rendering a recruit card and cache its upfront price element.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_addListEntry = WorldTownScreenHireDialogModule.prototype.addListEntry;
WorldTownScreenHireDialogModule.prototype.addListEntry = function (_data)
{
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

// Ensure the selected recruit's entry reflects the active price mode before updating details.
BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateDetailsPanel = WorldTownScreenHireDialogModule.prototype.updateDetailsPanel;
WorldTownScreenHireDialogModule.prototype.updateDetailsPanel = function (_element)
{
	if (_element !== null && _element !== undefined && _element.length > 0)
	{
		this.bbApplyEquipmentCostModeToEntry(_element.data('entry'));
	}

	BalancedBackgrounds.Hooks.WorldTownScreenHireDialogModule_updateDetailsPanel.call(this, _element);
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
