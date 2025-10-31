// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mytravaly/src/models/currency.dart';
import 'package:mytravaly/src/models/property_list.dart';
import 'package:mytravaly/src/models/search_list.dart';
import 'package:mytravaly/src/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://api.mytravaly.com/public/v1/';
  static const String authToken = '71523fdd8d26f585315b4233e39d9263';

  static Future<Map<String, dynamic>?> registerDevice(
    BuildContext context,
  ) async {
    final deviceInfo = DeviceInfoPlugin();
    Map<String, dynamic> deviceData = {};
    final prefs = await SharedPreferences.getInstance();

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceData = {
          "deviceModel": androidInfo.model,
          "deviceFingerprint": androidInfo.fingerprint,
          "deviceBrand": androidInfo.brand,
          "deviceId": androidInfo.id,
          "deviceName": androidInfo.device,
          "deviceManufacturer": androidInfo.manufacturer,
          "deviceProduct": androidInfo.product,
          "deviceSerialNumber": androidInfo.serialNumber,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceData = {
          "deviceModel": iosInfo.model,
          "deviceFingerprint": iosInfo.identifierForVendor ?? "unknown",
          "deviceBrand": "Apple",
          "deviceId": iosInfo.identifierForVendor ?? "unknown",
          "deviceName": iosInfo.name,
          "deviceManufacturer": "Apple",
          "deviceProduct": iosInfo.systemName,
          "deviceSerialNumber": "unknown",
        };
      }
    } catch (e) {
      print("Device Info Error: $e");
      return null;
    }

    final body = {"action": "deviceRegister", "deviceRegister": deviceData};
    final headers = {
      'authtoken': authToken,
      'Content-Type': 'application/json',
    };

    final request = http.Request('POST', Uri.parse(baseUrl));
    request.body = json.encode(body);
    request.headers.addAll(headers);

    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        final jsonResponse = json.decode(responseBody);
        final visitorToken = jsonResponse['data']['visitorToken'];
        await prefs.setString('visitorToken', visitorToken);
        print("Device Registered | Token: $visitorToken");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        return jsonResponse;
      } else {
        print(
          "Register API Failed: ${streamedResponse.statusCode} | $responseBody",
        );
        return null;
      }
    } catch (e) {
      print("Register Network Error: $e");
      return null;
    }
  }

  static Future<List<PropertiesList>?> getPopularStays({
    int limit = 10,
    String country = "India",
    String state = "Jharkhand",
    String city = "Jamshedpur",
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final visitorToken = prefs.getString('visitorToken');
    if (visitorToken == null) {
      print("PopularStays: Missing visitorToken");
      return null;
    }

    final headers = {
      'authtoken': authToken,
      'visitortoken': visitorToken,
      'Content-Type': 'application/json',
    };

    final body = {
      "action": "popularStay",
      "popularStay": {
        "limit": limit,
        "entityType": "Any",
        "filter": {
          "searchType": "byCity",
          "searchTypeInfo": {"country": country, "state": state, "city": city},
        },
        "currency": "INR",
      },
    };

    final request = http.Request('POST', Uri.parse(baseUrl));
    request.body = json.encode(body);
    request.headers.addAll(headers);

    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final jsonResponse = json.decode(responseBody);
        final List data = jsonResponse['data'] ?? [];
        print("PopularStays: ${data.length} hotels loaded");
        return data.map((e) => PropertiesList.fromJson(e)).toList();
      } else {
        print(
          "PopularStays API Error: ${streamedResponse.statusCode} | $responseBody",
        );
        return null;
      }
    } catch (e) {
      print("PopularStays Network Error: $e");
      return null;
    }
  }

  static Future<List<dynamic>> searchAutoComplete(String inputText) async {
    if (inputText.trim().length < 3) return [];

    final prefs = await SharedPreferences.getInstance();
    final visitorToken = prefs.getString('visitorToken');
    if (visitorToken == null) {
      print("AutoComplete: Missing visitorToken");
      return [];
    }

    final headers = {
      'authtoken': authToken,
      'visitortoken': visitorToken,
      'Content-Type': 'application/json',
    };

    final body = {
      "action": "searchAutoComplete",
      "searchAutoComplete": {
        "inputText": inputText,
        "searchType": [
          "byCity",
          "byState",
          "byCountry",
          "byRandom",
          "byPropertyName",
        ],
        "limit": 10,
      },
    };

    final request = http.Request('POST', Uri.parse(baseUrl));
    request.body = json.encode(body);
    request.headers.addAll(headers);

    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(responseBody);
        final data = jsonResponse['data'];

        if (data is! Map<String, dynamic>) return [];

        final autoCompleteList =
            data['autoCompleteList'] as Map<String, dynamic>?;
        if (autoCompleteList == null) return [];

        List<dynamic> results = [];
        void addFromCategory(String key) {
          final cat = autoCompleteList[key] as Map<String, dynamic>?;
          final list = cat?['listOfResult'] as List<dynamic>?;
          if (list != null) results.addAll(list);
        }

        addFromCategory('byPropertyName');
        addFromCategory('byStreet');
        addFromCategory('byCity');
        addFromCategory('byState');
        addFromCategory('byCountry');

        print("AutoComplete: $inputText → ${results.length} suggestions");
        return results;
      } else {
        print(
          "AutoComplete API Error: ${streamedResponse.statusCode} | $responseBody",
        );
        return [];
      }
    } catch (e) {
      print("AutoComplete Network Error: $e");
      return [];
    }
  }

  static Future<List<SearchResult>?> getSearchResultListOfHotels({
    required String checkIn,
    required String checkOut,
    required int rooms,
    required int adults,
    required int children,
    required String searchType,
    required List<String> searchQuery,
    List<String> accommodation = const ["all", "hotel"],
    List<String> arrayOfExcludedSearchType = const ["street"],
    int highPrice = 3000000,
    int lowPrice = 0,
    int limit = 5,
    String currency = "INR",
    List<String> preloaderList = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final visitorToken = prefs.getString('visitorToken');
    if (visitorToken == null) {
      print("SearchHotels: Missing visitorToken");
      return null;
    }

    final headers = {
      'authtoken': authToken,
      'visitortoken': visitorToken,
      'Content-Type': 'application/json',
    };

    final body = {
      "action": "getSearchResultListOfHotels",
      "getSearchResultListOfHotels": {
        "searchCriteria": {
          "checkIn": checkIn,
          "checkOut": checkOut,
          "rooms": rooms,
          "adults": adults,
          "children": children,
          "searchType": searchType,
          "searchQuery": searchQuery,
          "accommodation": accommodation,
          "arrayOfExcludedSearchType": arrayOfExcludedSearchType,
          "highPrice": "$highPrice",
          "lowPrice": "$lowPrice",
          "limit": limit,
          "preloaderList": preloaderList,
          "currency": currency,
          "rid": 0,
        },
      },
    };

    final request = http.Request('POST', Uri.parse(baseUrl));
    request.body = json.encode(body);
    request.headers.addAll(headers);

    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final jsonResponse = json.decode(responseBody);
        final List data = jsonResponse['data']?['arrayOfHotelList'] ?? [];
        print(
          "SearchHotels: ${searchQuery.first} → ${data.length} hotels found",
        );
        return data.map((e) => SearchResult.fromSearchResult(e)).toList();
      } else {
        print(
          "SearchHotels API Error: ${streamedResponse.statusCode} | $responseBody",
        );
        return null;
      }
    } catch (e) {
      print("SearchHotels Network Error: $e");
      return null;
    }
  }

  static Future<List<CurrencyInfo>?> getCurrencyList() async {
    final prefs = await SharedPreferences.getInstance();
    final visitorToken = prefs.getString('visitorToken');

    if (visitorToken == null) {
      print("getCurrencyList: Missing visitorToken");
      return null;
    }
    final headers = {'authtoken': authToken, 'visitortoken': visitorToken};

    final Map<String, dynamic> payload = {
      "action": "getCurrencyList",
      "getCurrencyList": {"baseCode": "INR"},
    };

    final request = http.Request('POST', Uri.parse(baseUrl));
    request.body = json.encode(payload);
    request.headers.addAll(headers);

    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(responseBody);

        // API contract: {"data":{"currencyList":[{...}, ...]}}
        final List<dynamic> currencyList =
            jsonResponse['data']?['currencyList'] ?? [];

        final result =
            currencyList
                .map((e) => CurrencyInfo.fromJson(e as Map<String, dynamic>))
                .toList();

        print("getCurrencyList: ${result.length} currencies loaded");
        return result;
      } else {
        print(
          "getCurrencyList API Error: ${streamedResponse.statusCode} | $responseBody",
        );
        return null;
      }
    } catch (e) {
      print("getCurrencyList Network Error: $e");
      return null;
    }
  }
}
