// Sales Order record type based on typical SAP S4HANA structure
public type SalesOrder record {
    string SalesOrder?;
    string SalesOrderType?;
    string SoldToParty?;
    string CreationDate?;
    string RequestedDeliveryDate?;
    string TotalNetAmount?;
    string TransactionCurrency?;
    string SalesOrderItem?;
    string Material?;
    string RequestedQuantity?;
    string RequestedQuantityUnit?;
};

// Response wrapper for SAP OData service
public type SalesOrderResponse record {
    SalesOrderValue d?;
};

public type SalesOrderValue record {
    SalesOrder[] results?;
};
