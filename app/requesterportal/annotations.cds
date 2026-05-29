using ProcurementService as service from '../../srv/procurement-service';

annotate service.PurchaseRequisitions with @(

    UI.HeaderInfo: {
        TypeName      : 'Purchase Requisition',
        TypeNamePlural: 'Purchase Requisitions',
        Title         : {
            Value: ItemDescription
        },
        Description: {
            Value: Status
        },
        ImageUrl : 'sap-icon://laptop'
    },
    
    UI.LineItem: [
        {
            $Type: 'UI.DataField',
            Label: 'ID',
            Value: ID
        },
        {
            $Type: 'UI.DataField',
            Label: 'Requester',
            Value: Requester
        },
        {
            $Type: 'UI.DataField',
            Label: 'Department',
            Value: Department
        },
        {
            $Type: 'UI.DataField',
            Label: 'Item Description',
            Value: ItemDescription
        },
        {
            $Type: 'UI.DataField',
            Label: 'Quantity',
            Value: Quantity
        },
        {
            $Type: 'UI.DataField',
            Label: 'Unit Cost',
            Value: EstimatedUnitCost
        },
        {
            $Type: 'UI.DataField',
            Label: 'Total Estimate',
            Value: TotalEstimate
        },
        {
            
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: criticality
        }
    ],

    UI.SelectionFields: [
        Status,
        Department
    ],

    UI.FieldGroup #General: {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Label: 'ID',
                Value: ID
            },
            {
                $Type: 'UI.DataField',
                Label: 'Requester',
                Value: Requester
            },
            {
                $Type: 'UI.DataField',
                Label: 'Department',
                Value: Department
            },
            {
                $Type: 'UI.DataField',
                Label: 'Item Description',
                Value: ItemDescription
            },
            {
                $Type: 'UI.DataField',
                Label: 'Quantity',
                Value: Quantity
            },
            {
                $Type: 'UI.DataField',
                Label: 'Estimated Unit Cost',
                Value: EstimatedUnitCost
            },
            {
                $Type: 'UI.DataField',
                Label: 'Total Estimate',
                Value: TotalEstimate
            },
            {
                
                $Type      : 'UI.DataField',
                Label      : 'Status',
                Value      : Status
            }
        ]
    },

    

    UI.Facets: [
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'PR Details',
            Target: '@UI.FieldGroup#General'
        }
    ],


    UI.Identification: [
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'submitPR',
            Label : 'Submit PR'
        },
        {
            
            $Type : 'UI.DataFieldForAction',
            Action: 'approvePR',
            Label : 'Approve PR'
        }
    ]
);


// annotate service.PurchaseRequisitions with {
//     Status @UI.Criticality: criticality;
// };

annotate service.PurchaseRequisitions with {

    Department @(
        Common.Label: 'Department',
        Common.ValueList: {
            Label         : 'Department',
            CollectionPath: 'PurchaseRequisitions',
            Parameters    : [
                {
                    $Type            : 'Common.ValueListParameterInOut',
                    LocalDataProperty: Department,
                    ValueListProperty: 'Department'
                }
            ]
        },
        Common.ValueListWithFixedValues: true
    );

    Status @(
        Common.Label: 'Status',
        Common.ValueList: {
            Label         : 'Status',
            CollectionPath: 'PurchaseRequisitions',
            Parameters    : [
                {
                    $Type            : 'Common.ValueListParameterInOut',
                    LocalDataProperty: Status,
                    ValueListProperty: 'Status'
                }
            ]
        },
        Common.ValueListWithFixedValues: true
    );

};

annotate service.PurchaseRequisitions with {
    Status @Common.FieldControl: #ReadOnly;
};


