using vendorpo as v from '../db/schema';

@requires: 'authenticated-user'
service ProcurementService {

    @restrict: [
        { grant: ['READ'],                       to: ['Buyer', 'Administrator'] },
        { grant: ['CREATE', 'UPDATE', 'DELETE'], to: ['Buyer', 'Administrator'] }
    ]
    entity Vendors as projection on v.Vendors;

    @odata.draft.enabled
    @restrict: [
        { grant: ['READ'],             to: ['Requester', 'Approver', 'Administrator'] },
        { grant: ['CREATE', 'UPDATE'], to: ['Requester', 'Administrator'] },
        { grant: ['DELETE'],           to: ['Administrator'] }
    ]
    entity PurchaseRequisitions as projection on v.PurchaseRequisitions
    actions {
        @restrict: [{ grant: 'EXECUTE', to: ['Requester', 'Administrator'] }]
        @Core.OperationAvailable: {
            $edmJson: { $and: [
                { $eq: [{ $Path: 'IsActiveEntity' }, true] },
                { $eq: [{ $Path: 'Status' }, 'Draft'] }
            ]}
        }
        action submitPR() returns String;

        @restrict: [{ grant: 'EXECUTE', to: ['Approver', 'Administrator'] }]
        @Core.OperationAvailable: {
            $edmJson: { $and: [
                { $eq: [{ $Path: 'IsActiveEntity' }, true] },
                { $eq: [{ $Path: 'Status' }, 'Submitted'] }
            ]}
        }
        action approvePR() returns String;

        @restrict: [{ grant: 'EXECUTE', to: ['Buyer', 'Administrator'] }]
        @Core.OperationAvailable: {
            $edmJson: { $and: [
                { $eq: [{ $Path: 'IsActiveEntity' }, true] },
                { $eq: [{ $Path: 'Status' }, 'Approved'] },
                { $ne: [{ $Path: 'hasPO' }, true] }
            ]}
        }
        action createPO() returns UUID;
    };

    @odata.draft.enabled
    @cds.redirection.target
    @restrict: [
        { grant: ['READ'],             to: ['Buyer', 'Approver', 'Administrator'] },
        { grant: ['CREATE', 'UPDATE'], to: ['Buyer', 'Administrator'] },
        { grant: ['DELETE'],           to: ['Administrator'] }
    ]
    entity PurchaseOrders as projection on v.PurchaseOrders
    actions {
        @restrict: [{ grant: 'EXECUTE', to: ['Buyer', 'Administrator'] }]
        @Core.OperationAvailable: {
            $edmJson: { $and: [
                { $eq: [{ $Path: 'IsActiveEntity' }, true] },
                { $eq: [{ $Path: 'Status' }, 'Created'] }
            ]}
        }
        action approvePO() returns String;

        @restrict: [{ grant: 'EXECUTE', to: ['Buyer', 'Administrator'] }]
        @Core.OperationAvailable: {
            $edmJson: { $and: [
                { $eq: [{ $Path: 'IsActiveEntity' }, true] },
                { $eq: [{ $Path: 'Status' }, 'Created'] }
            ]}
        }
        action rejectPO() returns String;
    };

    @restrict: [
        { grant: ['READ'],             to: ['Buyer', 'Approver', 'Administrator'] },
        { grant: ['CREATE', 'UPDATE'], to: ['Buyer', 'Administrator'] },
        { grant: ['DELETE'],           to: ['Administrator'] }
    ]
    entity POLineItems as projection on v.POLineItems;

    @restrict: [{ grant: ['READ', 'CREATE', 'UPDATE', 'DELETE'], to: ['Administrator'] }]
    entity NotificationLogs as projection on v.NotificationLogs;

    // @Analytics.AggregatedProperty #totalSpend: {
    //     Name                : 'totalSpend',
    //     AggregationMethod   : 'sum',
    //     AggregatableProperty: 'TotalValue',
    //     ![@Common.Label]    : 'Total Spend'
    // }
    // @Aggregation.ApplySupported: {
    //     Transformations      : [
    //         'aggregate',
    //         'groupby',
    //         'filter',
    //         'orderby',
    //         'top',
    //         'skip'
    //     ],
    //     Rollup               : #None,
    //     PropertyRestrictions : true,
    //     GroupableProperties  : [
    //         Vendor_ID,
    //         Status
    //     ],
    //     AggregatableProperties: [
    //         { Property: TotalValue }
    //     ]
    // }
    // @readonly
    // entity PurchaseOrderAnalytics as
    //     select from PurchaseOrders {
    //         key Vendor.ID as Vendor_ID,
    //         key Status,

    //         @Aggregation.default: #SUM
    //         TotalValue
    //     };

     @Analytics.AggregatedProperty #totalSpend: {
        Name                : 'totalSpend',
        AggregationMethod   : 'sum',
        AggregatableProperty: 'TotalValue',
        ![@Common.Label]    : 'Total Spend'
    }
    @Aggregation.ApplySupported: {
        Transformations      : [
            'aggregate',
            'groupby',
            'filter',
            'orderby',
            'top',
            'skip'
        ],
        Rollup               : #None,
        PropertyRestrictions : true,
        GroupableProperties  : [
            Vendor_ID,
            Status
        ],
        AggregatableProperties: [
            { Property: TotalValue }
        ]
    }
    @readonly
    entity PurchaseOrderAnalytics as
        projection on v.PurchaseOrderAnalytics {
            key Vendor_ID,
            key Status,
                TotalValue
        };
}