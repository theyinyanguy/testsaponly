import ballerina/http;

// SAP S4HANA system configuration
configurable string sapBaseUrl = "https://your-s4hana-system.com";
configurable string sapUsername = "your-username";
configurable string sapPassword = "your-password";

// HTTP client configuration for SAP
public http:ClientConfiguration sapClientConfig = {
    auth: {
        username: sapUsername,
        password: sapPassword
    },
    timeout: 30
};
