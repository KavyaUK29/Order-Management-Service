sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"analytic/test/integration/pages/PurchaseOrderAnalyticsList",
	"analytic/test/integration/pages/PurchaseOrderAnalyticsObjectPage"
], function (JourneyRunner, PurchaseOrderAnalyticsList, PurchaseOrderAnalyticsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('analytic') + '/test/flp.html#app-preview',
        pages: {
			onThePurchaseOrderAnalyticsList: PurchaseOrderAnalyticsList,
			onThePurchaseOrderAnalyticsObjectPage: PurchaseOrderAnalyticsObjectPage
        },
        async: true
    });

    return runner;
});

