const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

    const {
        GoodsReceipts,
        GoodsReceiptItems,
        PurchaseOrders,
        POLineItems
    } = cds.entities('vendorpo');


   this.on('confirmReceipt', async (req) => {

        const grID = req.params?.[0]?.ID;

        if (!grID) {
            req.error(400, 'Goods Receipt ID missing');
        }

        const gr = await SELECT.one.from(GoodsReceipts)
            .where({ ID: grID });

        if (!gr) {
            req.error(404, 'Goods Receipt not found');
        }

        
        const items = await SELECT.from(GoodsReceiptItems)
            .where({ GoodsReceipt_ID: grID });
            
        if (!items || items.length === 0) {
            req.error(400, 'No line items found');
        }

        let fullyReceived = true;

        for (const item of items) {

            const poLineID =
                item.POLineItem_ID ||
                item.POLineItem?.ID;

            if (!poLineID) {
                req.error(400, 'Please select PO Line Item in Line Receipts');
            }


            const poLine = await SELECT.one.from(POLineItems)
                .where({ ID: poLineID });

            if (!poLine) {
                req.error(400, `PO Line not found: ${poLineID}`);
            }

            const receivedQty = Number(item.ReceivedQty);

            if (isNaN(receivedQty)) {
                req.error(400, 'Invalid Received Quantity');
            }

            const updatedQty =
                Number(poLine.DeliveryQty || 0) +
                receivedQty;

            await UPDATE(POLineItems)
                .set({ DeliveryQty: updatedQty })
                .where({ ID: poLineID });

            if (updatedQty < poLine.Quantity) {
                fullyReceived = false;
            }
        }

        await UPDATE(GoodsReceipts)
            .set({
                Status: fullyReceived ? 'Completed' : 'Partial'
            })
            .where({ ID: grID });

        await UPDATE(PurchaseOrders)
            .set({
                Status: fullyReceived ? 'Closed' : 'PartiallyReceived'
            })
            .where({ ID: gr.PurchaseOrder_ID });

        return `Goods Receipt ${grID} confirmed successfully`;

    });


   
    this.on('getPendingDeliveries', async () => {
        console.log('pending delivery');

        return await SELECT.from(PurchaseOrders)
            .columns(
                'ID',
                'TotalValue',
                'Status',
                'DeliveryDate'
            )
            .where({
                Status: { in: ['Approved', 'PartiallyReceived'] }
            });
            
            

    });

});