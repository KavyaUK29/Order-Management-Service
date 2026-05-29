using ReceiptService as service from '../../srv/receipt-service';

annotate service.GoodsReceipts with @(

    UI.HeaderInfo: {
        TypeName: 'Goods Receipt',
        TypeNamePlural: 'Goods Receipts',
        Title       : { $Type: 'UI.DataField', Value: ID },
        Description : { $Type: 'UI.DataField', Value: Status }
    },

    UI.LineItem: [
        { $Type: 'UI.DataField', Label: 'Receipt ID', Value: ID },
        { $Type: 'UI.DataField', Label: 'Purchase Order', Value: PurchaseOrder_ID },
        { $Type: 'UI.DataField', Label: 'Received By', Value: ReceivedBy },
        { $Type: 'UI.DataField', Label: 'Receipt Date', Value: ReceiptDate },
        { $Type: 'UI.DataField', Label: 'Status', Value: Status }
    ],

    UI.FieldGroup #General: {
        $Type: 'UI.FieldGroupType',
        Data: [
            { $Type: 'UI.DataField', Label: 'Receipt ID', Value: ID },
            { $Type: 'UI.DataField', Label: 'Purchase Order', Value: PurchaseOrder_ID },
            { $Type: 'UI.DataField', Label: 'Received By', Value: ReceivedBy },
            { $Type: 'UI.DataField', Label: 'Receipt Date', Value: ReceiptDate },
            { $Type: 'UI.DataField', Label: 'Status', Value: Status }
        ]
    },

    UI.SelectionFields: [
        PurchaseOrder_ID,
        Status
    ],

    UI.Facets: [
        {
            $Type: 'UI.ReferenceFacet',
            Label: 'General Info',
            Target: '@UI.FieldGroup#General'
        },
        {
            $Type: 'UI.ReferenceFacet',
            Label: 'Line Receipts',
            Target: 'LineReceipts/@UI.LineItem'
        }
    ],

    UI.Identification: [
        {
            $Type: 'UI.DataFieldForAction',
            Action: 'ReceiptService.confirmReceipt',
            Label: 'Confirm Receipt'
        }
    ]

);



annotate service.GoodsReceiptItems with @(

    UI.LineItem: [
    
        {
            $Type: 'UI.DataField',
            Label: 'PO Line Item',
            Value: POLineItem_ID
        },

        {
            $Type: 'UI.DataField',
            Label: 'Description',
            Value: POLineItem.Description
        },
        {
            $Type: 'UI.DataField',
            Label: 'Received Quantity',
            Value: ReceivedQty
        }

    ]

);



annotate service.GoodsReceiptItems with {

    POLineItem_ID @(
        Common.Label: 'PO Line Item',
        Common.Text: POLineItem.Description,
        Common.TextArrangement: #TextOnly,
        Common.FieldControl: #Mandatory,

        Common.ValueList: {
            CollectionPath: 'POLineItems',

            Parameters: [
                {
                    $Type: 'Common.ValueListParameterInOut',
                    LocalDataProperty: POLineItem_ID,
                    ValueListProperty: 'ID'
                },

                {
                    $Type: 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Description'
                },
                {
                    $Type: 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Quantity'
                },
                {
                    $Type: 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'UnitPrice'
                }
            ]
        }
    );

};
annotate service.GoodsReceipts with {
    Status @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'GoodsReceipts',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : Status,
                    ValueListProperty : 'Status',
                },
            ],
            Label : 'status',
        },
        Common.ValueListWithFixedValues : true,
)};

annotate service.GoodsReceipts with {
    PurchaseOrder_ID @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'GoodsReceipts',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : PurchaseOrder_ID,
                    ValueListProperty : 'ID',
                },
            ],
            Label : 'purchaseOrder_ID',
        },
        Common.ValueListWithFixedValues : true,
)};

