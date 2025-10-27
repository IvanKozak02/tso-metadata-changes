@isTest
public class MrcGenerationServiceTest {
	@TestSetup
	static void makeData() {
		Database.insert(new NBU__Settings__c(NBU__Base_Currency__c = 'GBP'));
		Novidea_HPC__Product_Def__c multiSectionGeneralDef = new Novidea_HPC__Product_Def__c(Name = 'MultiSectionGeneralDef');
		Novidea_HPC__Product_Def__c defSection1 = new Novidea_HPC__Product_Def__c(Name = 'section 1');
		Novidea_HPC__Product_Def__c defSection2 = new Novidea_HPC__Product_Def__c(Name = 'section 2');
		Novidea_HPC__Product_Def__c sectionCompoundProductDefinition2 = new Novidea_HPC__Product_Def__c(
			Name = 'SectionCompoundParent2',
			Novidea_HPC__DeveloperName__c = 'SectionCompoundParent2'
		);
		Database.insert(
			new List<Novidea_HPC__Product_Def__c>{ multiSectionGeneralDef, defSection1, defSection2, sectionCompoundProductDefinition2 }
		);

		Novidea_HPC__General_Switches__c gs = new Novidea_HPC__General_Switches__c(Name = 'Default');
		gs.Novidea_HPC__Risk_Sequential_Number_Field__c = 'Novidea_HPC__Endorsement_Number__c';
		gs.Novidea_HPC__No_default_income_creation_Policy_RT_csv__c = 'Multi_Section,Section,Declaration_Multi_Section,Declaration_Section';
		gs.Novidea_HPC__Income_Premium_Field__c = 'Novidea_HPC__Premium__c';
		gs.Novidea_HPC__Multi_Section_Product_Definition_Id__c = multiSectionGeneralDef.Id;
		gs.Novidea_HPC__Income_Payment_Schedule_Field_Api__c = null;
		gs.Novidea_HPC__Income_Is_Approved_Field__c = 'Novidea_HPC__Is_Updated_by_Production__c';
		gs.Novidea_HPC__Third_Party_Main_Income_Field_Api__c = 'Novidea_HPC__Main_Income__c';
		gs.Novidea_HPC__Compound_Section_Header_Product_Def_Id__c = null;
		gs.Novidea_HPC__Policy_Collection_Type_Field_Api__c = '';
		gs.Novidea_HPC__CarrierPBDAllowedStatuses__c = 'Active';
		gs.Novidea_HPC__Third_Party_Main_Income_Field_Api__c = 'Novidea_HPC__Main_Income__c';
		gs.Novidea_HPC__Compound_Section_header_Product_Def_Id__c = sectionCompoundProductDefinition2.Id;
		Database.insert(gs);

		Novidea_HPC__Trigger__c triggerSetting = new Novidea_HPC__Trigger__c(Novidea_HPC__Stop_Validation_Rule__c = true);
		insert triggerSetting;

		Novidea_TMF__Time_Measurement_Settings__c tmfSettings = new Novidea_TMF__Time_Measurement_Settings__c(
			Name = 'Default',
			Novidea_TMF__Stop_Triggers__c = true,
			Novidea_TMF__Timing_Account_Field_Name__c = 'Test',
			Novidea_TMF__DefaultServiceTaskName__c = 'Test',
			Novidea_TMF__limit_rows__c = '10'
		);
		Database.insert(tmfSettings);
	}

	@isTest
	public static void testGenerateMrcSuccessOnPolicy() {
		Account client = new Account(Name = 'Test', Novidea_HPC__Status__c = 'Active');
		insert client;
		Novidea_HPC__Policy__c policy = new Novidea_HPC__Policy__c(Name = 'Test Policy', Novidea_HPC__Client__c = client.Id);
		insert policy;
		Test.startTest();
		Dynamic_Form__c dynamicForm = MrcGenerationService.createDynamicForm(policy.Id);
		insert dynamicForm;
		String result = MrcGenerationService.callDocomotion(dynamicForm.Id, policy.Id);
		Test.stopTest();
		dynamicForm = [SELECT Id, Stage__c, Policy__c FROM Dynamic_Form__c LIMIT 1];
		Assert.areEqual('Policy', dynamicForm.Stage__c);
		Assert.areEqual(policy.Id, dynamicForm.Policy__c);
		Assert.areEqual(Label.Successfully_Generated_the_MRC, result);
	}

	@isTest
	public static void testGenerateMrcSuccessOnRFQ() {
		Account client = new Account(
			Name = 'Test',
			Novidea_HPC__Status__c = 'Active',
			RecordTypeId = NOVU.RecordTypeUtils.getIdByDevNameAndFullSObjType('Business', 'Account'),
			BillingStreet = 'Test',
			BillingPostalCode = 'Test',
			BillingCity = 'Test'
		);
		insert client;

		Novidea_HPC__Application__c app = new Novidea_HPC__Application__c(Name = 'Test App', Novidea_HPC__Account__c = client.Id);
		insert app;

		Novidea_HPC__Request_for_Proposal__c rfq = new Novidea_HPC__Request_for_Proposal__c(
			Name = 'Test rfq',
			Novidea_HPC__Application__c = app.Id
		);
		insert rfq;
		Test.startTest();
		Dynamic_Form__c dynamicForm = MrcGenerationService.createDynamicForm(rfq.Id);
		insert dynamicForm;
		String result = MrcGenerationService.callDocomotion(dynamicForm.Id, rfq.Id);
		Test.stopTest();
		dynamicForm = [SELECT Id, Stage__c, Quote_RFQ__c FROM Dynamic_Form__c LIMIT 1];
		Assert.areEqual('Quote (RFQ)', dynamicForm.Stage__c);
		Assert.areEqual(rfq.Id, dynamicForm.Quote_RFQ__c);
		Assert.areEqual(Label.Successfully_Generated_the_MRC, result);
	}

	@isTest
	public static void testGenerateMrcSuccessOnProposal() {
		Account client = new Account(
			Name = 'Test',
			Novidea_HPC__Status__c = 'Active',
			RecordTypeId = NOVU.RecordTypeUtils.getIdByDevNameAndFullSObjType('Business', 'Account'),
			BillingStreet = 'Test',
			BillingPostalCode = 'Test',
			BillingCity = 'Test'
		);
		insert client;
		Novidea_HPC__Application__c app = new Novidea_HPC__Application__c(Name = 'Test App', Novidea_HPC__Account__c = client.Id);
		insert app;
		Novidea_HPC__Proposal__c proposal = new Novidea_HPC__Proposal__c(Name = 'Test proposal', Novidea_HPC__Application__c = app.Id);
		insert proposal;
		Test.startTest();
		Dynamic_Form__c dynamicForm = MrcGenerationService.createDynamicForm(proposal.Id);
		insert dynamicForm;
		String result = MrcGenerationService.callDocomotion(dynamicForm.Id, proposal.Id);
		Test.stopTest();
		dynamicForm = [SELECT Id, Stage__c, Quote_Proposal__c FROM Dynamic_Form__c LIMIT 1];
		Assert.areEqual('Quote (Proposal)', dynamicForm.Stage__c);
		Assert.areEqual(proposal.Id, dynamicForm.Quote_Proposal__c);
		Assert.areEqual(Label.Successfully_Generated_the_MRC, result);
	}

	@isTest
	public static void testCallDocomotionError() {
		String invalidRecordId = '001xxxxxxxxxxxx';
		Test.startTest();
		String result;
		try {
			Novidea_HPC__Policy__c policy = new Novidea_HPC__Policy__c(Name = 'Test Policy');
			insert policy;
			result = MrcGenerationService.callDocomotion(invalidRecordId, policy.Id);
		} catch (Exception ex) {
			result = ex.getMessage();
		}
		Test.stopTest();
		Assert.areEqual('Invalid id: 001xxxxxxxxxxxx', result);
	}

	@isTest
	public static void testCreateDynamicFormError() {
		Contact con = new Contact(LastName = 'Test');
		insert con;
		Test.startTest();
		// this will result as an error becuase we do not have a lookup for con
		Dynamic_Form__c dynamicForm = MrcGenerationService.createDynamicForm(con.Id);
		Test.stopTest();
		Assert.areEqual(null, dynamicForm);
	}
}