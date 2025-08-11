import 'package:api_projects/model/photo.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class DioKullanimi extends StatelessWidget {
  const DioKullanimi({super.key});

  Future<List<Photo>> _getPhotos() async {
    try {
      await Future.delayed(Duration(seconds: 1));
      final dio = Dio();
      var url = "https://jsonplaceholder.typicode.com/photos";
      var response = await dio.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final List<Photo> photoList = data
            .map((e) => Photo.fromJson(e))
            .toList();
        return photoList;
      } else {
        return [];
      }
    } on DioException catch (e) {
      return Future.error(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Photo>>(
      future: _getPhotos(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          var photoList = snapshot.data!;
          return ListView.builder(
            itemBuilder: (context, index) {
              var oAnKiEleman = photoList[index];
              return ExpansionTile(
                leading: CircleAvatar(
                  child: Text(oAnKiEleman.albumId.toString()),
                ),
                title: Text(oAnKiEleman.title),
                trailing: CircleAvatar(
                  child: Image.network(oAnKiEleman.thumbnailUrl),
                ),
                children: [Image.network(oAnKiEleman.url)],
              );
            },
          );
        } else if (snapshot.hasError) {
          return Center(child: Text("Hata Oluştu"));
        } else {
          return Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
