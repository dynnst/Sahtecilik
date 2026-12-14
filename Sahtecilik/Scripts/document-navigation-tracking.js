(function ($) {
    'use strict';

    $(function () {
        var $selector = $('#sel-reference-doc');
        if (!$selector.length) return;

        var lastDocumentId = parseInt($selector.val(), 10) || 0;
        var token = $('input[name="__RequestVerificationToken"]').last().val();

        function record(toId, fromId) {
            if (!toId || toId <= 0) return;
            $.ajax({
                url: $selector.data('track-url'),
                type: 'POST',
                data: {
                    __RequestVerificationToken: token,
                    fromDocumentId: fromId > 0 ? fromId : null,
                    toDocumentId: toId,
                    pagePath: window.location.pathname
                }
            });
        }

        if (lastDocumentId > 0) record(lastDocumentId, 0);

        $selector.on('change.documentNavigation', function () {
            var nextId = parseInt($(this).val(), 10) || 0;
            if (nextId > 0 && nextId !== lastDocumentId) record(nextId, lastDocumentId);
            lastDocumentId = nextId;
        });
    });
})(jQuery);
