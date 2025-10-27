public class LocalMessageDBLog {
@InvocableMethod(label='Message to Debug Log' description='Writes a message to the debug log.')
    public static void writeToDebugLog(List<String> messages) {
        for (String message : messages) {
            System.debug(message);
        }
    }
}