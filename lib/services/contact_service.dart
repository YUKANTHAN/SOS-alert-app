
import 'package:shared_preferences/shared_preferences.dart';

class ContactService {
  static const String _contactsKey = 'trusted_contacts';

  Future<List<String>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_contactsKey) ?? [];
  }

  Future<void> addContact(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final contacts = await getContacts();
    if (!contacts.contains(phoneNumber)) {
      contacts.add(phoneNumber);
      await prefs.setStringList(_contactsKey, contacts);
    }
  }

  Future<void> removeContact(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final contacts = await getContacts();
    if (contacts.contains(phoneNumber)) {
      contacts.remove(phoneNumber);
      await prefs.setStringList(_contactsKey, contacts);
    }
  }
}
