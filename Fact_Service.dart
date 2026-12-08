import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final service = GetIt.instance;

class FactService {

Future<List<String>> fetchFacts({int limit = 5}) async {
  try{

    final resp = await service<Dio>().get('/facts');

    final List<dynamic> facts = resp.data as List<dynamic>;

    return facts
    .map((fact) => (fact as Map<String, dynamic>)['fact'] as String).toList(); 
  }
  on DioException catch (e){
print("ошибка api: ${e.message}");
if(e.response != null){
  print('Статус: ${e.response?.statusCode}');
  print('Тело: ${e.response?.data}');
}
return[];
  }catch (e){
    print("Неожиданная ошибка $e");
    return[];
  }
} 

}
