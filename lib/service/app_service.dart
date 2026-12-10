import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:teraschool/reference/reference.dart';

class AppService {
  static Future<DateTime?> getInternetTime() async {
    DateTime? dateResponse;
    try {
      var getTime = await getCurrentTime();
      final utcDatetime = getTime.data;

      return DateTime.parse(utcDatetime).toLocal();

      print(DateTime.parse(getTime.data).toLocal());
      // print('testing');
      // final response = await http.get(Uri.parse('http://worldtimeapi.org/api/timezone/Etc/UTC'));
      //
      // final data = jsonDecode(response.body);
      // final utcDatetime = data['utc_datetime'];
      // print(DateTime.parse(utcDatetime).toLocal());
      // return DateTime.parse(utcDatetime);
    } catch (e) {
      print(e);
      return null;
    }
  }

  static Future<File?> downloadAndCacheFile(String url, String fileName) async {
    Dio dio = Dio();
    Directory cacheDir = await getTemporaryDirectory();
    String filePath = '${cacheDir.path}/$fileName';

    // Check if the file already exists in the cache
    File cachedFile = File(filePath);
    if (await cachedFile.exists()) {
      print('File already cached at: $filePath');
      return cachedFile;
    }

    try {
      await dio.download(url, filePath);
      return File(filePath);
    } catch (error) {
      print('Error downloading file: $error');
      return null;
    }
  }
}
