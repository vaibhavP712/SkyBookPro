public with sharing class DashboardController {

    public class DashboardMetrics {

        @AuraEnabled public Integer todayBookings;
        @AuraEnabled public Decimal todayRevenue;
        @AuraEnabled public Integer pendingGroups;
        @AuraEnabled public Integer cancellations;

    }

    @AuraEnabled(cacheable=true)
    public static DashboardMetrics getDashboardMetrics() {

        DashboardMetrics m = new DashboardMetrics();

        Date today = Date.today();

        m.todayBookings = [
            SELECT COUNT()
            FROM Booking__c
            WHERE Booking_Date__c = :today
            AND Agent__c = :UserInfo.getUserId()
        ];

        AggregateResult revenue = [
            SELECT SUM(Total_Amount__c) total
            FROM Booking__c
            WHERE Booking_Date__c = :today
            AND Agent__c = :UserInfo.getUserId()
            AND Booking_Status__c = 'Confirmed'
        ];

        m.todayRevenue = (Decimal)revenue.get('total');

        if (m.todayRevenue == null) {
            m.todayRevenue = 0;
        }

        m.pendingGroups = [
            SELECT COUNT()
            FROM Booking__c
            WHERE Is_Group_Booking__c = true
            AND Agent__c = :UserInfo.getUserId()
            AND Booking_Status__c = 'Draft'
        ];

        m.cancellations = [
            SELECT COUNT()
            FROM Refund__c
            WHERE Refund_Status__c != 'Completed'
        ];

        return m;
    }

}