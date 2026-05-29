sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"goodreciept/test/integration/pages/GoodsReceiptsList",
	"goodreciept/test/integration/pages/GoodsReceiptsObjectPage"
], function (JourneyRunner, GoodsReceiptsList, GoodsReceiptsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('goodreciept') + '/test/flp.html#app-preview',
        pages: {
			onTheGoodsReceiptsList: GoodsReceiptsList,
			onTheGoodsReceiptsObjectPage: GoodsReceiptsObjectPage
        },
        async: true
    });

    return runner;
});

