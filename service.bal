import ballerina/http;
import ballerina/log;

// `core` is the shared framework, mounted as a git submodule at modules/core.
// The import path is this package's own org and name, plus the module name.
import samples/card_api.core;

# Request payload for card verification.
#
# + cardNumber - the card number to verify, with or without separators
public type VerifyRequest record {|
    string cardNumber;
|};

service /cards on new http:Listener(8080) {

    # Verifies a card number.
    #
    # + payload - the card number to verify
    # + return - the validation outcome
    resource function post verify(VerifyRequest payload) returns core:CardValidationResult {
        core:CardValidationResult result = core:validateCard(payload.cardNumber);

        // Only the masked number is ever logged.
        log:printInfo("card verification completed"
                + " card=" + result.maskedNumber
                + " brand=" + result.brand.toString()
                + " valid=" + result.valid.toString());

        return result;
    }

    # Liveness probe.
    #
    # + return - "OK" while the service is up
    resource function get health() returns string {
        return "OK";
    }
}
