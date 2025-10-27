public with sharing class FormGenerationFactory {

    public Callable getFormGeneration(String formType) {
        switch on formType {
            when 'perform' {
                return new PerformFormGeneration();
            }
            when else {
                return null;
            }
        }
    }
}