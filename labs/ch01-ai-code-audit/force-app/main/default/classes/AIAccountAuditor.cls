public without sharing class AIAccountAuditor {
    
    // BUG 1: 'without sharing' exposes records the user shouldn't access
    // BUG 2: String concatenation creates a SOQL Injection vulnerability
    // BUG 3: SOQL query and DML inside a for-loop breaks Governor Limits on 200+ records
    public static void flagHighValueAccounts(List<Account> incomingAccounts, String industryFilter) {
        for (Account acc : incomingAccounts) {
            String query = 'SELECT Id, Name, Rating FROM Account WHERE Id = \'' + acc.Id + '\' AND Industry LIKE \'%' + industryFilter + '%\'';
            List<Account> matched = Database.query(query);
            
            if (!matched.isEmpty()) {
                matched[0].Rating = 'Hot';
                update matched[0];
            }
        }
    }
}