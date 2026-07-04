public with sharing class DuffelOfferRequestService {

    @AuraEnabled
    public static List<DuffelOfferWrapper> searchFlights(
        String origin,
        String destination,
        Date departureDate,
        Integer adults,
        String cabinClass
    ) {

        if (String.isBlank(origin) || String.isBlank(destination) || departureDate == null) {
            throw new AuraHandledException(
                'Origin, Destination and Departure Date are required.'
            );
        }

        if (adults == null || adults < 1) {
            adults = 1;
        }

        /*---------------- Request Body ----------------*/

        Map<String,Object> requestBody = new Map<String,Object>();
        Map<String,Object> data = new Map<String,Object>();

        List<Object> passengers = new List<Object>();

        for(Integer i = 0; i < adults; i++){

            passengers.add(
                new Map<String,Object>{
                    'type' => 'adult'
                }
            );

        }

        List<Object> slices = new List<Object>{

            new Map<String,Object>{

                'origin' => origin.trim().toUpperCase(),
                'destination' => destination.trim().toUpperCase(),
                'departure_date' => String.valueOf(departureDate)

            }

        };

        data.put('passengers', passengers);
        data.put('slices', slices);

        if(!String.isBlank(cabinClass)){
            data.put('cabin_class', cabinClass.toLowerCase());
        }

        requestBody.put('data', data);

        /*---------------- HTTP Callout ----------------*/

        HttpRequest req = new HttpRequest();

        req.setEndpoint('callout:Duffel_API/air/offer_requests?return_offers=true');
        req.setMethod('POST');

        req.setHeader('Accept','application/json');
        req.setHeader('Content-Type','application/json');
        req.setHeader('Duffel-Version','v2');

        req.setBody(JSON.serialize(requestBody));

        Http http = new Http();
        HttpResponse res = http.send(req);

        System.debug('STATUS = ' + res.getStatusCode());
        System.debug('BODY = ' + res.getBody());
       

        if(res.getStatusCode() < 200 || res.getStatusCode() >= 300){

            throw new AuraHandledException(
                'Duffel Error : ' + res.getBody()
            );

        }

        /*---------------- Parse Response ----------------*/

        Map<String,Object> responseMap =
            (Map<String,Object>)JSON.deserializeUntyped(res.getBody());

        List<DuffelOfferWrapper> offers =
            new List<DuffelOfferWrapper>();

        if(responseMap == null){
            return offers;
        }

        Map<String,Object> dataMap =
            (Map<String,Object>)responseMap.get('data');

        if(dataMap == null){
            return offers;
        }

        List<Object> offerList =
            (List<Object>)dataMap.get('offers');

        if(offerList == null){
            return offers;
        }

        for(Object obj : offerList){

            Map<String,Object> offerMap =
                (Map<String,Object>)obj;

            DuffelOfferWrapper offer =
                new DuffelOfferWrapper();

            offer.offerId =
                (String)offerMap.get('id');

            offer.totalAmount =
                offerMap.containsKey('total_amount')
                ? Decimal.valueOf(
                    String.valueOf(
                        offerMap.get('total_amount')
                    )
                )
                : null;

            offer.totalCurrency =
                (String)offerMap.get('total_currency');

            offer.cabinClass =
                (String)offerMap.get('cabin_class');

            if(offerMap.containsKey('expires_at')
                && offerMap.get('expires_at') != null){

                offer.expiresAt =
                    Datetime.valueOfGmt(
                        String.valueOf(
                            offerMap.get('expires_at')
                        ).replace('T',' ').replace('Z','')
                    );

            }

            /* Airline */

            if(offerMap.containsKey('owner')){

                Map<String,Object> ownerMap =
                    (Map<String,Object>)offerMap.get('owner');

                if(ownerMap != null){

                    offer.airline =
                        (String)ownerMap.get('name');

                }

            }

            /* Slice */

            if(offerMap.containsKey('slices')){

                List<Object> sliceList =
                    (List<Object>)offerMap.get('slices');

                if(sliceList != null && !sliceList.isEmpty()){

                    Map<String,Object> firstSlice =
                        (Map<String,Object>)sliceList[0];

                    Map<String,Object> originMap =
                        (Map<String,Object>)firstSlice.get('origin');

                    Map<String,Object> destinationMap =
                        (Map<String,Object>)firstSlice.get('destination');

                    if(originMap != null){

                        offer.origin =
                            (String)originMap.get('iata_code');

                    }

                    if(destinationMap != null){

                        offer.destination =
                            (String)destinationMap.get('iata_code');

                    }
                    /* Departure & Arrival */

if(firstSlice.get('segments') != null){

    List<Object> segmentList =
        (List<Object>)firstSlice.get('segments');

    offer.segments = new List<DuffelSegmentWrapper>();

    for(Object segObj : segmentList){

        Map<String,Object> seg =
            (Map<String,Object>)segObj;

        DuffelSegmentWrapper wrapper =
            new DuffelSegmentWrapper();

        wrapper.segmentId = (String)seg.get('id');

        wrapper.flightNumber =
    (String)seg.get('marketing_carrier_flight_number');

if(String.isBlank(wrapper.flightNumber)){
    wrapper.flightNumber =
        (String)seg.get('operating_carrier_flight_number');
}

System.debug('Flight Number = ' + wrapper.flightNumber);

        wrapper.departureTime =
            Datetime.valueOfGmt(
                String.valueOf(seg.get('departing_at'))
                .replace('T',' ')
                .replace('Z','')
            );

        wrapper.arrivalTime =
            Datetime.valueOfGmt(
                String.valueOf(seg.get('arriving_at'))
                .replace('T',' ')
                .replace('Z','')
            );

        Map<String,Object> carrier =
            (Map<String,Object>)seg.get('operating_carrier');

        if(carrier != null){

            wrapper.operatingCarrierName =
                (String)carrier.get('name');

            wrapper.carrierCode =
                (String)carrier.get('iata_code');

        }

        offer.segments.add(wrapper);

    }

    if(!offer.segments.isEmpty()){

    offer.departureTime =
        offer.segments[0].departureTime;

    offer.arrivalTime =
        offer.segments[offer.segments.size()-1].arrivalTime;

    offer.flightNumber =
        offer.segments[0].flightNumber;

    System.debug('Offer flight number = ' + offer.flightNumber);

    offer.operatingCarrierName =
        offer.segments[0].operatingCarrierName;
}

}

                }

            }

            offers.add(offer);

        }

        return offers;

    }

}