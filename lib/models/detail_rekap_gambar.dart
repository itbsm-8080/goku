import 'dart:convert';
import 'dart:typed_data';

DetailRekapGambar detailRekapGambarFromJson(String str) =>
    DetailRekapGambar.fromJson(json.decode(str));

String detailRekapGambarToJson(DetailRekapGambar data) =>
    json.encode(data.toJson());

class DetailRekapGambar {
    final Uint8List? fotoBytes; // untuk blob
    final String? fotoPath;     // untuk path string

    DetailRekapGambar({this.fotoBytes, this.fotoPath});

    factory DetailRekapGambar.fromJson(Map<String, dynamic> json) {
        if (json['foto'] is Map && json['foto']['data'] != null) {
            // kasus blob
            return DetailRekapGambar(
                fotoBytes: Uint8List.fromList(
                    (json['foto']['data'] as List).map((e) => e as int).toList(),
                ),
            );
        } else if (json['foto'] is String) {
            // kasus path string
            return DetailRekapGambar(
                fotoPath: json['foto'],
            );
        } else {
            return DetailRekapGambar();
        }
    }

    Map<String, dynamic> toJson() => {
        "fotoBytes": fotoBytes,
        "fotoPath": fotoPath,
    };
}
