import ballerina/http;
import ballerina/test;

import samples/card_api.core;

http:Client testClient = check new ("http://localhost:8080/cards");

@test:Config {}
function testHealthEndpoint() returns error? {
    string response = check testClient->/health();
    test:assertEquals(response, "OK");
}

@test:Config {}
function testVerifyValidCard() returns error? {
    core:CardValidationResult response = check testClient->/verify.post({
        cardNumber: "4539 1488 0343 6467"
    });
    test:assertTrue(response.valid);
    test:assertEquals(response.brand, core:VISA);
    test:assertEquals(response.maskedNumber, "************6467");
}

@test:Config {}
function testVerifyInvalidCard() returns error? {
    core:CardValidationResult response = check testClient->/verify.post({
        cardNumber: "4539148803436468"
    });
    test:assertFalse(response.valid);
    test:assertEquals(response.reason, "card number failed the Luhn checksum");
}

@test:Config {}
function testResponseNeverEchoesTheFullNumber() returns error? {
    core:CardValidationResult response = check testClient->/verify.post({
        cardNumber: "5555555555554444"
    });
    test:assertFalse(response.maskedNumber.includes("5555555555554444"));
    test:assertEquals(response.maskedNumber, "************4444");
}
