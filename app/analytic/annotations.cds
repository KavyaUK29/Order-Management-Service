using ProcurementService as service from '../../srv/procurement-service';

annotate service.PurchaseOrderAnalytics : Vendor_ID with @(
    Common.Label                   : 'Vendor',
    Common.ValueListWithFixedValues: true,
    Common.ValueList               : {
        $Type         : 'Common.ValueListType',
        CollectionPath: 'Vendors',
        Parameters    : [
            {
                $Type            : 'Common.ValueListParameterOut',
                LocalDataProperty: Vendor_ID,
                ValueListProperty: 'ID'
            }
        ]
    }
);

annotate service.PurchaseOrderAnalytics : Status with @(
    Common.Label                   : 'Status',
    Common.ValueListWithFixedValues: true,
    Common.ValueList               : {
        $Type         : 'Common.ValueListType',
        CollectionPath: 'PurchaseOrders',
        Parameters    : [
            {
                $Type            : 'Common.ValueListParameterOut',
                LocalDataProperty: Status,
                ValueListProperty: 'Status'
            }
        ]
    }
);

annotate service.PurchaseOrderAnalytics : TotalValue with @(
    Common.Label: 'Total Value'
);


annotate service.PurchaseOrderAnalytics with @(

    UI.HeaderInfo: {
        $Type         : 'UI.HeaderInfoType',
        TypeName      : 'Purchase Order',
        TypeNamePlural: 'Purchase Orders',
        Title         : {
            $Type: 'UI.DataField',
            Value: Vendor_ID
        },
        Description   : {
            $Type: 'UI.DataField',
            Value: Status
        }
    },

    UI.SelectionFields: [
        Vendor_ID,
        Status
    ],

    UI.Chart: {
        $Type           : 'UI.ChartDefinitionType',
        Title           : 'PO Spend by Vendor',
        ChartType       : #Column,
        Dimensions      : [ Vendor_ID ],
        DynamicMeasures : [
            '@Analytics.AggregatedProperty#totalSpend'
        ],
        MeasureAttributes: [
            {
                $Type          : 'UI.ChartMeasureAttributeType',
                DynamicMeasure : '@Analytics.AggregatedProperty#totalSpend',
                Role           : #Axis1
            }
        ],
        DimensionAttributes: [
            {
                $Type    : 'UI.ChartDimensionAttributeType',
                Dimension: Vendor_ID,
                Role     : #Category
            }
        ]
    },

    UI.DataPoint #SpendKPI: {
        $Type : 'UI.DataPointType',
        Title : 'Total Spend',
        Value : TotalValue
    },

    UI.KPI #SpendKPI: {
        DataPoint        : '@UI.DataPoint#SpendKPI',
        SelectionVariant : { SelectOptions: [] }
    },

    
    UI.LineItem: [
        {
            $Type            : 'UI.DataField',
            Value            : Vendor_ID,
            Label            : 'Vendor',
            ![@UI.Importance]: #High
        },
        {
            $Type            : 'UI.DataField',
            Value            : Status,
            Label            : 'Status',
            ![@UI.Importance]: #High
        },
        {
            $Type            : 'UI.DataField',
            Value            : TotalValue,
            Label            : 'Total Value',
            ![@UI.Importance]: #High
        }
    ],


    UI.Facets: [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'GeneralFacet',
            Label : 'General Info',
            Target: '@UI.FieldGroup#General'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'SpendFacet',
            Label : 'Spend Details',
            Target: '@UI.FieldGroup#Spend'
        }
    ],

    
    UI.FieldGroup #General: {
        $Type: 'UI.FieldGroupType',
        Label: 'General Info',
        Data : [
            { $Type: 'UI.DataField', Value: Vendor_ID, Label: 'Vendor' },
            { $Type: 'UI.DataField', Value: Status,    Label: 'Status' }
        ]
    },

    UI.FieldGroup #Spend: {
        $Type: 'UI.FieldGroupType',
        Label: 'Spend Details',
        Data : [
            { $Type: 'UI.DataField', Value: TotalValue, Label: 'Total Value' }
        ]
    },


    UI.PresentationVariant: {
        $Type          : 'UI.PresentationVariantType',
        Visualizations : [ '@UI.Chart', '@UI.LineItem' ],
        SortOrder      : [{
            Property  : TotalValue,
            Descending: true
        }]
    },

    UI.SelectionPresentationVariant #Default: {
        SelectionVariant    : { SelectOptions: [] },
        PresentationVariant : '@UI.PresentationVariant'
    }

);