public with sharing class DuffelService {

    private static final String NAMED_CREDENTIAL = 'callout:Duffel_API';

    /**
     * Generic POST callout to any Duffel endpoint via the Duffel_API
     * Named Credential (auth header is injected automatically by
     * the associated External Credential — never set here).
     *
     * @param relativePath  Path appended after the Named Credential, e.g.
     *                      '/air/offer_requests?return_offers=true'
     * @param requestBody   Map to be JSON-serialized as the request body
     */
    public static HttpResponse post(String relativePath, Map<String, Object> requestBody) {

        HttpRequest req = new HttpRequest();

        req.setEndpoint(NAMED_CREDENTIAL + relativePath);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Duffel-Version', 'v2');
        req.setBody(JSON.serialize(requestBody));

        Http http = new Http();
        return http.send(req);
    }
}