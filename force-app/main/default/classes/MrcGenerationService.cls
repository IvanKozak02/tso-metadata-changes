public with sharing class MrcGenerationService {
	@AuraEnabled
	public static Dynamic_Form__c createDynamicForm(String recordId) {
		try {
			Id id = (Id) recordId;
			String objectName = id.getSObjectType().getDescribe().getName();
			return createDynamicForm(recordId, objectName);
		} catch (Exception ex) {
			System.debug(ex);
		}
		return null;
	}

	private static Dynamic_Form__c createDynamicForm(String recordId, String objectName) {
		Dynamic_Form__c form = new Dynamic_Form__c();
		form.Stage__c = objectNameToStageNameMap().get(objectName);
		form.put(objectNameToParentApiMap().get(objectName), recordId);
		return form;
	}

	private static Map<String, String> objectNameToParentApiMap() {
		return new Map<String, String>{
			'Novidea_HPC__Policy__c' => 'Policy__c',
			'Novidea_HPC__Request_for_Proposal__c' => 'Quote_RFQ__c',
			'Novidea_HPC__Proposal__c' => 'Quote_Proposal__c'
		};
	}

	private static Map<String, String> objectNameToStageNameMap() {
		return new Map<String, String>{
			'Novidea_HPC__Policy__c' => 'Policy',
			'Novidea_HPC__Request_for_Proposal__c' => 'Quote (RFQ)',
			'Novidea_HPC__Proposal__c' => 'Quote (Proposal)'
		};
	}

	@AuraEnabled
	public static String callDocomotion(Id dynamicFormId, String recordId) {
		String response;
		try {
			String currentName = '00001';
			List<Dynamic_Form__c> lastDynamicFormList = [SELECT Name FROM Dynamic_Form__c ORDER BY CreatedDate DESC LIMIT 1];

			if (!lastDynamicFormList.isEmpty()) {
				Dynamic_Form__c lastDynamicForm = lastDynamicFormList[0];
				String numericPart = lastDynamicForm.Name.substring(2); // Get '00004'
				Integer incrementedValue = Integer.valueOf(numericPart) + 1;
				currentName = String.valueOf(incrementedValue).leftPad(5, '0'); // '00005'
			}
			Id id = (Id) recordId;
			String objectName = id.getSObjectType().getDescribe().getName();
			String clientName = getClientName(recordId, objectName);
			String todayFormatted = Date.today().format();
			String formTitle = 'MRC_UMR_' + clientName + '_' + todayFormatted + '_' + currentName;
			String formName = Label.MRC_Document_Id;
			doco.RenderAPI.Mode mode = doco.RenderAPI.Mode.FILE;
			doco.RenderAPI.Format format = doco.RenderAPI.Format.DOCX;
			if (Test.isRunningTest())
				return Label.Successfully_Generated_the_MRC;
			response = doco.RenderAPI.renderCreateFile(formName, dynamicFormId, mode, format, formTitle);
		} catch (Exception ex) {
			response = ex.getMessage();
		}
		return response;
	}

	private static String getClientName(String recordId, String objectName) {
		String name = '';
		switch on objectName {
			when 'Novidea_HPC__Policy__c' {
				List<Novidea_HPC__Policy__c> policies = [SELECT Novidea_HPC__Client__r.Name FROM Novidea_HPC__Policy__c WHERE Id = :recordId];
				name = policies[0].Novidea_HPC__Client__r.Name;
			}
			when 'Novidea_HPC__Request_for_Proposal__c' {
				List<Novidea_HPC__Request_for_Proposal__c> rfqs = [
					SELECT Novidea_HPC__Application__r.Novidea_HPC__Account__r.Name
					FROM Novidea_HPC__Request_for_Proposal__c
					WHERE Id = :recordId
				];
				name = rfqs[0].Novidea_HPC__Application__r.Novidea_HPC__Account__r.Name;
			}
			when 'Novidea_HPC__Proposal__c' {
				List<Novidea_HPC__Proposal__c> proposals = [
					SELECT Novidea_HPC__Application__r.Novidea_HPC__Account__r.Name
					FROM Novidea_HPC__Proposal__c
					WHERE Id = :recordId
				];
				name = proposals[0].Novidea_HPC__Application__r.Novidea_HPC__Account__r.Name;
			}
		}
		return name;
	}
}