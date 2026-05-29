using vendorpo from '../db/schema';

@requires: 'authenticated-user'
service ReceiptService {

    @restrict: [
        { grant: ['READ', 'CREATE'], to: ['Requester', 'Administrator'] },
        { grant: ['UPDATE', 'DELETE'], to: ['Administrator'] }
    ]
    @odata.draft.enabled
    entity GoodsReceipts as projection on vendorpo.GoodsReceipts
    actions {
        @restrict: [{ grant: 'EXECUTE', to: ['Requester', 'Administrator'] }]
        action confirmReceipt() returns String;
    };

    @restrict: [
        { grant: ['READ', 'CREATE'], to: ['Requester', 'Administrator'] },
        { grant: ['UPDATE', 'DELETE'], to: ['Administrator'] }
    ]
    entity GoodsReceiptItems as projection on vendorpo.GoodsReceiptItems;

    @restrict: [{ grant: 'EXECUTE', to: ['Buyer', 'Approver', 'Administrator'] }]
    function getPendingDeliveries()
        returns array of {
            ID           : UUID;
            TotalValue   : Decimal(15,2);
            Status       : String;
            DeliveryDate : Date;
        };
}