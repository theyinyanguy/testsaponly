import ballerinax/sap;

// Initialize SAP client for S4HANA system
final sap:Client sapClient = check new (sapBaseUrl, sapClientConfig);
