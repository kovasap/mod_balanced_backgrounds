/* =========================================================================================
 * Balanced Backgrounds - Tooltip Raw HTML Support for Background Affinities Panel
 * =========================================================================================
 * Enables our 2-column HTML Talent Affinities panel inside background tooltips to render
 * cleanly in standalone Vanilla (without requiring Reforged or MSU). When Reforged is
 * loaded, Reforged already unescapes `rawHTMLInText`, and this hook safely becomes a no-op.
 * ========================================================================================= */

var BalancedBackgrounds = window.BalancedBackgrounds || { Hooks: {} };
window.BalancedBackgrounds = BalancedBackgrounds;

(function ()
{
	if (typeof TooltipModule === 'undefined' || !TooltipModule.prototype)
	{
		return;
	}

	function unescapeHTMLTags(_elem)
	{
		if (!_elem || _elem.length === 0)
		{
			return;
		}

		var html = _elem.html();
		if (typeof html === 'string' && html.indexOf('&lt;') !== -1)
		{
			_elem.html(html.replace(/&lt;/g, '<').replace(/&gt;/g, '>'));
		}
	}

	if (typeof TooltipModule.prototype.addHeaderDescriptionDiv === 'function')
	{
		BalancedBackgrounds.Hooks.TooltipModule_addHeaderDescriptionDiv = TooltipModule.prototype.addHeaderDescriptionDiv;
		TooltipModule.prototype.addHeaderDescriptionDiv = function (_parentDIV, _data)
		{
			var ret = BalancedBackgrounds.Hooks.TooltipModule_addHeaderDescriptionDiv.call(this, _parentDIV, _data);
			if (ret !== null && _data && (_data.bbRawHTML === true || _data.rawHTMLInText === true))
			{
				unescapeHTMLTags(ret.find('.description:first'));
			}
			return ret;
		};
	}
})();
