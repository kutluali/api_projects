import 'dart:convert';
import 'package:api_projects/model/person.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class JsonExamp extends StatelessWidget {
  Future<List<Person>> _loadJson() async {
    try {
      await Future.delayed(Duration(seconds: 1));
      var jsonString = await rootBundle.loadString("assets/data/persons.json");

      Map<String, dynamic> jsonMap = json.decode(jsonString);
      debugPrint(jsonMap["persons"][0]["sevdigiRenkler"][1].toString());

      List<dynamic> jsonList = jsonMap['persons'];
      List<Person> kisiler = jsonList.map((e) => Person.fromJson(e)).toList();

      for (var kisi in kisiler) {
        debugPrint(kisi.isim);
      }
      return kisiler;
    } catch (e) {
      debugPrint(e.toString());
      return Future.error(e);
    }
  }

  const JsonExamp({super.key});

  @override
  Widget build(BuildContext context) {
    _loadJson();
    return FutureBuilder<List<Person>>(
      future: _loadJson(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          var myPersonList = snapshot.data!;
          return ListView.builder(
            itemBuilder: (context, index) {
              var onePerson = myPersonList[index];
              return ListTile(
                title: Text(onePerson.isim),
                subtitle: Text(onePerson.adress.toString()),
                leading: CircleAvatar(child: Text(onePerson.id.toString())),
              );
            },

            itemCount: myPersonList.length,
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
