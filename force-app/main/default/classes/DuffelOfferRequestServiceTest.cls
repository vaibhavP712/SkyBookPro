@isTest
private class DuffelOfferRequestServiceTest {

    @isTest
    static void searchFlightsTest() {

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelOfferRequestMock()
        );

        Test.startTest();

        List<DuffelOfferWrapper> offers =
            DuffelOfferRequestService.searchFlights(
                'DEL',
                'BOM',
                Date.today().addDays(10),
                1,
                'economy'
            );

        Test.stopTest();

        System.assertEquals(1, offers.size());
        System.assertEquals(
            'off_123',
            offers[0].offerId
        );
    }
}