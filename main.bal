import ballerina/http;
import ballerinax/sap;

// HTTP service to expose sales order endpoints
service /api/v1 on new http:Listener(8080) {

    // GET endpoint to retrieve sales orders from SAP S4HANA
    resource function get salesorders(http:Caller caller, http:Request request,
            string? salesOrderType = (),
            string? soldToParty = (),
            int 'limit = 100) returns error? {

        // Build OData query parameters
        string odataPath = "/sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrder";

        // Construct filter conditions
        string[] filters = [];
        if salesOrderType is string {
            filters.push(string `SalesOrderType eq '${salesOrderType}'`);
        }
        if soldToParty is string {
            filters.push(string `SoldToParty eq '${soldToParty}'`);
        }

        // Build query string
        string[] queryParts = ["$format=json", string `$top=${'limit.toString()}`];
        if filters.length() > 0 {
            string filterString = string:'join(" and ", ...filters);
            queryParts.push(string `$filter=${filterString}`);
        }
        string queryString = string:'join("&", ...queryParts);
        string fullPath = string `${odataPath}?${queryString}`;

        // Call SAP S4HANA system
        SalesOrderResponse|sap:ClientError sapResponse = sapClient->get(fullPath, 
                                                                        targetType = SalesOrderResponse);

        if sapResponse is sap:ClientError {
            // Handle SAP client error
            http:Response errorResponse = new;
            errorResponse.statusCode = 500;
            errorResponse.setJsonPayload({
                "error": "Failed to retrieve sales orders from SAP",
                "message": sapResponse.message()
            });
            check caller->respond(errorResponse);
            return;
        }

        // Extract sales orders from response
        SalesOrder[] salesOrders = [];
        SalesOrderValue? responseData = sapResponse.d;
        if responseData is SalesOrderValue {
            SalesOrder[]? results = responseData.results;
            if results is SalesOrder[] {
                salesOrders = results;
            }
        }

        // Prepare successful response
        json responsePayload = {
            "status": "success",
            "count": salesOrders.length(),
            "data": salesOrders.toJson()
        };

        http:Response successResponse = new;
        successResponse.statusCode = 200;
        successResponse.setJsonPayload(responsePayload);
        check caller->respond(successResponse);
    }

    // GET endpoint to retrieve a specific sales order by ID
    resource function get salesorders/[string salesOrderId](http:Caller caller, http:Request request) returns error? {

        // Build OData path for specific sales order
        string odataPath = string `/sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrder('${salesOrderId}')`;
        string fullPath = string `${odataPath}?$format=json`;

        // Call SAP S4HANA system for specific sales order
        SalesOrder|sap:ClientError sapResponse = sapClient->get(fullPath,
                                                                targetType = SalesOrder);

        if sapResponse is sap:ClientError {
            // Handle SAP client error
            http:Response errorResponse = new;
            errorResponse.statusCode = 404;
            errorResponse.setJsonPayload({
                "error": "Sales order not found",
                "message": sapResponse.message()
            });
            check caller->respond(errorResponse);
            return;
        }

        // Prepare successful response
        json responsePayload = {
            "status": "success",
            "data": sapResponse.toJson()
        };

        http:Response successResponse = new;
        successResponse.statusCode = 200;
        successResponse.setJsonPayload(responsePayload);
        check caller->respond(successResponse);
    }
}
