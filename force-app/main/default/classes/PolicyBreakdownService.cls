public with sharing class PolicyBreakdownService {
	@InvocableMethod(label='Call Save Breakdowns Dispatcher' description='Call Save Breakdowns Dispatcher')
	public static List<Response> callSaveBreakdownsDispatcher(List<PolicyBreakdownServiceWrapper> wrappers) {
		List<Response> responses = new List<Response>();
		Novidea_HPC__Policy_Breakdown__c policyBreakdown = wrappers[0].policyBreakdown;
		Map<String, Object> policyBreakdownMap = new Map<String, Object>();
		for (String fieldName : policyBreakdown.getSObjectType().getDescribe().fields.getMap().keySet()) {
			if (policyBreakdown.get(fieldName) != null) {
				policyBreakdownMap.put(fieldName, policyBreakdown.get(fieldName));
			}
		}

		List<Object> inputList = new List<Object>{
			new Map<String, Object>{
				'data' => new Map<String, Object>{ 'records' => new List<Object>{ policyBreakdownMap } },
				'metaData' => new Map<String, Object>()
			}
		};

		NOVU.NovideaRequest request = new NOVU.NovideaRequest(
			'Novidea_HPC.BinderDispatcher',
			'Novidea_HPC.ConnectDeclarationToBinderApi',
			'savePolicyBreakdowns',
			null,
			null,
			inputList,
			null
		);
		NOVU.NovideaResponse response = (NOVU.NovideaResponse) NOVU.ActionsController.ActionsCall(request, 'Novidea_HPC.BinderDispatcher');
		Response resp = new Response();
		resp.message = response.Message;
		resp.success = response.Success;
		if(resp.success){
			Map<String, List<Map<String, String>>> dataMap = (Map<String, List<Map<String, String>>>)response.Data;
			Map<String, String> pbdIdsMap = dataMap?.get('Novidea_HPC__Policy_Breakdown__c')[0];
			resp.pbdId = (Id) pbdIdsMap.get('Id');
		}
		responses.add(resp);
		System.debug(resp);
		return responses;
	}
	
	public class PolicyBreakdownServiceWrapper {
		@InvocableVariable
		public Novidea_HPC__Policy_Breakdown__c policyBreakdown;
	}


	public class Response {
		@InvocableVariable(label='Message' description='')
		public String message;
		
		@InvocableVariable(label='Success' description='')
		public Boolean success;
		
		@InvocableVariable(label='Policy Breakdown Id' description='')
		public Id pbdId;
	}
}