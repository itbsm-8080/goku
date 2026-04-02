// To parse this JSON data, do
//
//     final dataHistoryRekap = dataHistoryRekapFromJson(jsonString);

import 'dart:convert';
import 'dart:typed_data';

Foto fotoFromJson(String str) => Foto.fromJson(json.decode(str));

String fotoToJson(Foto data) => json.encode(data.toJson());

class Foto {
    Foto({
        required this.foto,
    });

    List foto;

    factory Foto.fromJson(Map<String, dynamic> json) => Foto(
        foto: Uint8List.fromList((json['foto']['data'] as List)
             .map((e) => e as int)
             .toList()),
    );

    Map<String, dynamic> toJson() => {

        "foto": foto
    };
}
