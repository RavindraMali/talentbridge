@isTest
private class CandidateControllerTest {
    @TestSetup()
    static void setup(){
        insert new List<Candidate__c>{
            new Candidate__c(First_Name__c='Asha', Last_Name__c ='Patel', Email__c = 'asha.test@example.com', Location__c = 'Pune', Skill__c = 'Java', Experience_Years__c=3),
            new Candidate__c(First_Name__c='jay', Last_Name__c ='mali', Email__c = 'jay.test@example.com', Location__c = 'Ahmedabad', Skill__c = 'Java', Experience_Years__c=2)
        };
    }

    @IsTest
    static void columnConfigReturnsActiveColumns() {
        List<CandidateController.ColumnConfig> cols = CandidateController.getColumnConfig();
        Assert.isFalse(cols.isEmpty(), 'Column metadata records should be deployed');
    }

    @isTest
    static void searchBytermReturnsMatch(){
        List<Candidate__c> result = CandidateController.searchCandidates('Asha', '');
        Assert.areEqual(1, result.size(), 'Only Asha Should match');
    }

    @isTest
    static void searchByLocationMatch(){
        List<Candidate__c> result = CandidateController.searchCandidates(null, 'Ahmedabad');
        Assert.areEqual(1, result.size(), 'Only Ahemdabad candidates should match');
    }
    @isTest
    static void NoFilterRetunAll(){
        List<Candidate__c> result  = CandidateController.searchCandidates(null, null);
        Assert.areEqual(2, result.size(), 'Both candidates should be returned');
    }
}