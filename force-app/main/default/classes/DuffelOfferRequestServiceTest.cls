@isTest
private class DuffelOfferRequestServiceTest {
  // Simulates a no-offers / error response, to satisfy BRD §11.1's
  // "Mock successful and failed API responses" requirement - the
  // original test only covered the success path.
  private class NoOffersMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(422);
      res.setBody('{"errors":[{"message":"No offers found"}],"offers":[]}');
      return res;
    }
  }

  @isTest
  static void searchFlightsTest() {
    Test.setMock(HttpCalloutMock.class, new DuffelOfferRequestMock());

    Test.startTest();

    List<DuffelOfferWrapper> offers = DuffelOfferRequestService.searchFlights(
      'DEL',
      'BOM',
      Date.today().addDays(10),
      1,
      'economy'
    );

    Test.stopTest();

    System.assertEquals(1, offers.size());
    System.assertEquals('off_123', offers[0].offerId);
  }

  @isTest
  static void searchFlightsNoOffersReturnsEmptyListTest() {
    Test.setMock(HttpCalloutMock.class, new NoOffersMock());

    Test.startTest();

    List<DuffelOfferWrapper> offers = DuffelOfferRequestService.searchFlights(
      'DEL',
      'XXX',
      Date.today().addDays(10),
      1,
      'economy'
    );

    Test.stopTest();

    System.assertEquals(0, offers.size());
  }

  @isTest
  static void searchFlightsDefaultsAdultsAndCabinClassTest() {
    Test.setMock(HttpCalloutMock.class, new DuffelOfferRequestMock());

    Test.startTest();

    // null adults / blank cabinClass should not throw - service
    // defaults them internally
    List<DuffelOfferWrapper> offers = DuffelOfferRequestService.searchFlights(
      'DEL',
      'BOM',
      Date.today().addDays(10),
      null,
      null
    );

    Test.stopTest();

    System.assertEquals(1, offers.size());
  }
}
