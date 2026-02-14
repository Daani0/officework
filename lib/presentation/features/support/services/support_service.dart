import '../../../../core/constants/dio_client.dart';
import '../models/support_model.dart';

class SupportService {
  final DioClient _dioClient;

  SupportService(this._dioClient);

  Future<ContactFormModel> submitContactForm(ContactFormModel form) async {
    final response = await _dioClient.post(
      "/MHealthCoachContactForm",
      data: form.toJson(),
    );

    return ContactFormModel.fromJson(response.data);
  }
}
