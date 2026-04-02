// To parse this JSON data, do
//
//     final dataListPfMarketing = dataListPfMarketingFromJson(jsonString);

import 'dart:convert';

DataListPfMarketing dataListPfMarketingFromJson(String str) => DataListPfMarketing.fromJson(json.decode(str));

String dataListPfMarketingToJson(DataListPfMarketing data) => json.encode(data.toJson());

class DataListPfMarketing {
    DataListPfMarketing({
        required this.marketing,
        required this.nilai,
    });

    String marketing;
    int nilai;

    factory DataListPfMarketing.fromJson(Map<String, dynamic> json) => DataListPfMarketing(
        marketing: json["Marketing"],
        nilai: json["Nilai"],
    );

    Map<String, dynamic> toJson() => {
        "Marketing": marketing,
        "Nilai": nilai,
    };
}
