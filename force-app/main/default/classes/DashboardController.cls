public with sharing class DashboardController {
  public class DashboardMetrics {
    @AuraEnabled
    public Integer todayBookings;
    @AuraEnabled
    public Decimal todayRevenue;
    @AuraEnabled
    public Integer pendingGroups;
    @AuraEnabled
    public Integer cancellations;
  }

  @AuraEnabled(cacheable=true)
  public static DashboardMetrics getDashboardMetrics() {
    DashboardMetrics m = new DashboardMetrics();

    Date today = Date.today();

    m.todayBookings = [
      SELECT COUNT()
      FROM Booking__c
      WHERE Booking_Date__c = :today AND Agent__c = :UserInfo.getUserId()
    ];

    AggregateResult revenue = [
      SELECT SUM(Total_Amount__c) total
      FROM Booking__c
      WHERE
        Booking_Date__c = :today
        AND Agent__c = :UserInfo.getUserId()
        AND Booking_Status__c = 'Confirmed'
    ];

    m.todayRevenue = (Decimal) revenue.get('total');

    if (m.todayRevenue == null) {
      m.todayRevenue = 0;
    }

    m.pendingGroups = [
      SELECT COUNT()
      FROM Booking__c
      WHERE
        Is_Group_Booking__c = TRUE
        AND Agent__c = :UserInfo.getUserId()
        AND Booking_Status__c = 'Draft'
    ];

    // FIX: previously queried ALL Refund__c org-wide, unlike the
    // other three metrics on this card which all scope to the
    // current agent. Refund__c has no direct Agent__c field, so
    // scoping goes through Booking__r.Agent__c. Also excluding
    // 'Rejected' now, not just 'Completed' - both are terminal
    // states per BRD §4.2, so a rejected refund isn't really an
    // "active" cancellation case either.
    m.cancellations = [
      SELECT COUNT()
      FROM Refund__c
      WHERE
        Refund_Status__c NOT IN ('Completed', 'Rejected')
        AND Booking__r.Agent__c = :UserInfo.getUserId()
    ];

    return m;
  }
}
