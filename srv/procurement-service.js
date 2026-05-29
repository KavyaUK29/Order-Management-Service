const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

    const {
        PurchaseRequisitions,
        PurchaseOrders,
        POLineItems,
        NotificationLogs,
        Vendors
    } = cds.entities('vendorpo');

    this.before(['CREATE', 'UPDATE'], PurchaseRequisitions, async (req) => {
        if (req.data.Quantity && req.data.EstimatedUnitCost) {
            req.data.TotalEstimate =
                req.data.Quantity * req.data.EstimatedUnitCost;
        }
    });

    this.before(['CREATE', 'UPDATE'], POLineItems, async (req) => {
        if (req.data.Quantity && req.data.UnitPrice) {
            req.data.LineTotal = req.data.Quantity * req.data.UnitPrice;
        }
    });

    this.before(['CREATE', 'UPDATE'], Vendors, async (req) => {
        if (!req.user.is('Buyer') && !req.user.is('Administrator')) {
            req.error(403, 'Only Buyer/Admin can modify vendor data');
        }
    });


 this.on('submitPR', async (req) => {

    const prID = req.params?.[0]?.ID;

    if (!prID) req.error(400, 'PR ID missing');

    await UPDATE('vendorpo.PurchaseRequisitions')
        .set({ Status: 'Submitted' })
        .where({ ID: prID });
    req.notify(`PR ${prID} submitted successfully`);
});

 this.on('approvePR', async (req) => {

    const prID = req.params?.[0]?.ID;

    if (!prID) req.error(400, 'PR ID missing');

    const pr = await SELECT.one.from('vendorpo.PurchaseRequisitions')
        .where({ ID: prID });

    await UPDATE('vendorpo.PurchaseRequisitions')
        .set({
            Status: 'Approved',
            ApprovedBy: req.user.id
        })
        .where({ ID: prID });

    const lineTotal = pr.Quantity * pr.EstimatedUnitCost;

    await INSERT.into('vendorpo.PurchaseOrders').entries({
        ID             : cds.utils.uuid(),
        PRReference_ID : prID,
        TotalValue     : lineTotal,
        Status         : 'Pending',
        DeliveryDate   : new Date()
    });

    req.notify(`PR ${prID} approved and PO created`);
});


this.before('createPO', async (req) => {
        const prID = req.params[0].ID;

        const pr = await SELECT.one.from(PurchaseRequisitions)
            .where({ ID: prID });

        if (!pr || pr.Status !== 'Approved') {
            req.error(400, 'Purchase Requisition must be approved before PO creation');
        }
    });

this.on('createPO', async (req) => {

    const prID = req.params?.[0]?.ID;

    if (!prID) req.error(400, 'PR ID missing');

    const pr = await SELECT.one.from(PurchaseRequisitions)
        .where({ ID: prID });

    if (!pr) req.error(404, 'PR not found');

    let vendorID;

    if (req.data.Vendor?.ID) {
        vendorID = req.data.Vendor.ID;
    } else if (req.data.Vendor_ID) {
        vendorID = req.data.Vendor_ID;
    } else {
        req.error(400, 'Vendor is required');
    }

    const poID = cds.utils.uuid();


    await INSERT.into(PurchaseOrders).entries({
        ID: poID,

       
        Vendor_ID: vendorID,
        PRReference_ID: prID,

        TotalValue: pr.Quantity * pr.EstimatedUnitCost,
        Status: 'Created',
        DeliveryDate: new Date()
    });

    await INSERT.into(POLineItems).entries({
        ID: cds.utils.uuid(),

        PurchaseOrder_ID: poID,

        Description: pr.ItemDescription,
        Quantity: pr.Quantity,
        UnitPrice: pr.EstimatedUnitCost,
        DeliveryQty: 0,
        LineTotal: pr.Quantity * pr.EstimatedUnitCost
    });

    return poID;
});


this.on('approvePO', async (req) => {

    
const {
    PurchaseOrders,
    POLineItems,
    GoodsReceipts,
    GoodsReceiptItems
} = cds.entities('vendorpo');


    const poID = req.params?.[0]?.ID || req.data?.ID;

    if (!poID) {
        req.error(400, 'PO ID missing');
    }

    await UPDATE(PurchaseOrders)
        .set({
            Status: 'Approved',
            ApprovedBy: req.user.id
        })
        .where({ ID: poID });

   
    const grID = cds.utils.uuid();

    await INSERT.into(GoodsReceipts).entries({
        ID: grID,
        PurchaseOrder_ID: poID,
        ReceivedBy: req.user.id,
        ReceiptDate: new Date(),
        Status: 'Pending'
    });

    const poItems = await SELECT.from(POLineItems)
        .where({ PurchaseOrder_ID: poID });


    const grItems = poItems.map(item => ({
        ID: cds.utils.uuid(),
        GoodsReceipt_ID: grID,
        POLineItem_ID: item.ID,
        ReceivedQty: 0
    }));

    if (grItems.length > 0) {
        await INSERT.into(GoodsReceiptItems).entries(grItems);
    }

    req.notify(`PO ${poID} approved successfully`);
});

 this.on('rejectPO', async (req) => {

    const poID = req.params?.[0]?.ID || req.data?.ID; 

    if (!poID) {
        req.error(400, 'PO ID missing');
    }

    await UPDATE(PurchaseOrders)
        .set({
            Status: 'Rejected'
        })
        .where({ ID: poID });

    req.notify(`PO ${poID} rejected successfully`);
});


});
