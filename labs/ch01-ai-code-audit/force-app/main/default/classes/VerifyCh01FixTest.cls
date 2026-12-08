@IsTest
private class VerifyCh01FixTest {
    
    @IsTest
    static void testBulkAndSecurityFix() {
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 150; i++) {
            testAccounts.add(new Account(Name = 'Enterprise Client ' + i, Industry = 'Technology'));
        }
        insert testAccounts;
        
        Test.startTest();
        // If SOQL/DML is still inside the loop, this will throw System.LimitException: Too many SOQL queries: 101
        AIAccountAuditor.flagHighValueAccounts(testAccounts, 'Technology');
        Test.stopTest();
        
        Integer updatedCount = [SELECT COUNT() FROM Account WHERE Rating = 'Hot'];
        System.assertEquals(150, updatedCount, 'All 150 Technology accounts must be updated to Hot in bulk.');
    }
}