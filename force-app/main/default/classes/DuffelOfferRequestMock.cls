@isTest
global class DuffelOfferRequestMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest req) {

        HttpResponse res = new HttpResponse();

        res.setStatusCode(200);

        res.setBody(
        '{' +
            '"offers":[' +
                '{' +
                    '"id":"off_123",' +
                    '"total_amount":"5000",' +
                    '"total_currency":"INR"' +
                '}' +
            ']' +
        '}'
        );

        return res;
    }
}