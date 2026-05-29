sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"requesterportal/test/integration/pages/PurchaseRequisitionsList",
	"requesterportal/test/integration/pages/PurchaseRequisitionsObjectPage"
], function (JourneyRunner, PurchaseRequisitionsList, PurchaseRequisitionsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('requesterportal') + '/test/flp.html#app-preview',
        pages: {
			onThePurchaseRequisitionsList: PurchaseRequisitionsList,
			onThePurchaseRequisitionsObjectPage: PurchaseRequisitionsObjectPage
        },
        async: true
    });

    return runner;
});

