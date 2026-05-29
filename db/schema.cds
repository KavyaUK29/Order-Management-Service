namespace vendorpo;
using { managed } from '@sap/cds/common';

entity Vendors : managed {
    key ID          : UUID;
    VendorCode      : String(20);
    Name            : String(150) @mandatory;
    Category        : String(50);
    Email           : String(100) @mandatory @assert.format: '^[^@]+@[^@]+\.[^@]+$';
    PaymentTerms    : String(50);
    Rating          : Integer @assert.range: [1,5];
    Status          : String enum { Active; Blocked; Blacklisted; };
}

entity PurchaseRequisitions : managed {
    key ID              : UUID;
    Requester           : String(100) @mandatory;
    Department          : String(100) @mandatory;
    ItemDescription     : String(255) @mandatory;
    itemImage           : String(500);
    Quantity            : Decimal(15,2) @mandatory @assert.range: [1,100000];
    EstimatedUnitCost   : Decimal(15,2) @mandatory @assert.range: [1,9999999];
    TotalEstimate       : Decimal(15,2);
    Status              : String enum { Draft; Submitted; Approved; Rejected; } default 'Draft';
    statusCode          : Integer;
    criticality         : Integer;
    hasPO               : Boolean;
    rating              : Integer;
    ApprovedBy          : String(100);
    to_PurchaseOrders   : Association to many PurchaseOrders
                            on to_PurchaseOrders.PRReference = $self;
}

entity PurchaseOrders : managed {
    key ID              : UUID;
    Vendor_ID           : UUID;                                          
    Vendor              : Association to Vendors on Vendor.ID = Vendor_ID;
    PRReference         : Association to PurchaseRequisitions;
    LineItems           : Composition of many POLineItems
                            on LineItems.PurchaseOrder = $self;
    TotalValue          : Decimal(15,2) @mandatory;
    Status              : String enum {
        Draft; Created; Approved; Rejected; PartiallyReceived; Closed;
    } default 'Draft';
    ApprovedBy          : String(100);
    DeliveryDate        : Date @mandatory;
}

entity POLineItems {
    key ID              : UUID;
    PurchaseOrder       : Association to PurchaseOrders;
    Description         : String(255) @mandatory;
    Quantity            : Decimal(15,2) @mandatory;
    UnitPrice           : Decimal(15,2) @mandatory @assert.range: [1,9999999];
    DeliveryQty         : Decimal(15,2) default 0;
    LineTotal           : Decimal(15,2);
    to_GoodsReceipts    : Association to many GoodsReceiptItems
                            on to_GoodsReceipts.POLineItem = $self;
}

entity GoodsReceipts : managed {
    key ID              : UUID;
    PurchaseOrder_ID    : UUID;                                         
    PurchaseOrder       : Association to PurchaseOrders
                            on PurchaseOrder.ID = PurchaseOrder_ID;
    ReceivedBy          : String(100) @mandatory;
    ReceiptDate         : Date @mandatory;
    Status              : String enum { Pending; Partial; Completed; };
    LineReceipts        : Composition of many GoodsReceiptItems
                            on LineReceipts.GoodsReceipt = $self;
}

entity GoodsReceiptItems {
    key ID              : UUID;
    GoodsReceipt        : Association to GoodsReceipts;
    POLineItem_ID       : UUID;                                        
    POLineItem          : Association to POLineItems
                            on POLineItem.ID = POLineItem_ID;
    ReceivedQty         : Decimal(15,2);
}

entity NotificationLogs : managed {
    key ID      : UUID;
    UserID      : String(100) @mandatory;
    Message     : String(500) @mandatory;
    Type        : String(50);
}





// @readonly
// @Aggregation.ApplySupported: {
//     Transformations      : ['aggregate', 'groupby', 'filter', 'top', 'skip', 'orderby'],
//     GroupableProperties  : [Vendor_ID, Status],
//     AggregatableProperties: [{ Property: TotalValue }]
// }
// entity PurchaseOrderAnalytics as
//     select from PurchaseOrders {
//         key Vendor.ID as Vendor_ID,
//         key Status,

//         @Aggregation.default: #SUM
//         sum(TotalValue) as TotalValue : Decimal(15,2)
//     }
//     group by Vendor.ID, Status;


@readonly
@Analytics.query: true
entity PurchaseOrderAnalytics as
    select from PurchaseOrders {
        key Vendor.ID as Vendor_ID,
        key Status,

        @Aggregation.default: #SUM
        sum(TotalValue) as TotalValue : Decimal(15,2)
    }
    group by Vendor.ID, Status;