public with sharing class SterlingKnightAccountStatement implements System.Schedulable{
    NBU.FormGeneratorBatch batchInstance;
    public SterlingKnightAccountStatement() {
        batchInstance = new NBU.FormGeneratorBatch();
        batchInstance.formGenerationName = 'SterlingKnightAccountStatement';
    }
    public void execute(SchedulableContext context){
        Database.executeBatch(batchInstance, 5);
    }
}