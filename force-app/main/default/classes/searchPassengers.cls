public class searchPassengers {
@AuraEnabled(cacheable=true)
public static List<Contact> searchPassengers(
    String searchTerm
) {

    List<List<SObject>> results =
        [
            FIND :searchTerm + '*'
            IN ALL FIELDS
            RETURNING
            Contact(
                Id,
                Name,
                Email
            )
        ];

    return (List<Contact>)results[0];
}
}