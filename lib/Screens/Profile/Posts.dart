import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:path/path.dart';
import 'package:ubuntu/Screens/components/postpage.dart';
import 'package:ubuntu/components/copole.dart';
import 'package:ubuntu/main.dart';
import 'package:ubuntu/models/user_model.dart';
import 'package:ubuntu/network/network_utils.dart';
import 'package:ubuntu/network/rest_apis.dart';
import 'package:ubuntu/utils/colors.dart';
import 'package:ubuntu/utils/common.dart';
import 'package:ubuntu/utils/model_keys.dart';
import 'package:ubuntu/utils/string_extensions.dart';
import 'package:ubuntu/utils/utls.dart';

class PostCreation extends StatefulWidget {
  final User currentUser;
  PostCreation(this.currentUser);

  @override
  PostCreationState createState() => PostCreationState();
}

class PostCreationState extends State<PostCreation> with SingleTickerProviderStateMixin {
  bool _isBlurred = true;
  late TabController _tabController;

  double _uploadProgress = 0.0; // Add this line
  bool _isUploading = false; // Add this line

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    Rks.onclickAddMedia = onclickAddMedia;
    Rks.source = source;
    Rks.uploadFile = uploadFile;
  }

  void _handleTabSelection() {
    setState(() {
      _isBlurred = true;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future source(BuildContext context,
      {delete_id, update_id, isprofile, onfinish}) async {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return CupertinoAlertDialog(
              title: Text("Add pictures".tr().toString()),
              content: isprofile != null
                  ? sourceSelect(
                      context: context,
                      callback: (croppedFile) async {
                        await uploadFile(croppedFile,
                            delete_id: delete_id,
                            update_id: update_id,
                            onfinish: onfinish,
                            isprofile: isprofile);
                      })
                  : sourceSelect2(
                      context: context,
                      callback: (croppedFile,
                          {bool isVideoparam = false}) async {
                        if (Rks.postdescriptor!["go"] == "go") {
                          Rks.postdescriptor!["go"] = "no";
                          await uploadFile(croppedFile,
                              delete_id: delete_id,
                              update_id: update_id,
                              onfinish: onfinish,
                              isprofile: isprofile,
                              isVideoparam: isVideoparam,
                          );
                        }
                      }),
              insetAnimationCurve: Curves.decelerate,
              actions: <Widget>[]);
        });
  }

  Future uploadFile(File? image,
      {delete_id, update_id, onfinish, isprofile = null, isVideoparam}) async {
    appStore.setLoading(true);

    var user = {
      "delete_id": delete_id,
      "update_id": update_id,
      "title": Rks.postdescriptor!["title"],
      "description": Rks.postdescriptor!["description"],
      "tags": Rks.postdescriptor!["tags"],
      "${(isVideoparam ?? false) ? "video" : "image"}Id": update_id,
    };

    if (delete_id != null || image == null) {
    } else {
      String fileExtension = extension(image.path).toLowerCase();

      if (!image.existsSync()) {
        toast("Image is not available", print: true);
        appStore.setLoading(false);
        return;
      }

      // Determine if this is video or image based on parameter first, then fallback to extension
      bool isVideoFile = isVideoparam ?? isVideo(fileExtension);
      String path = isVideoFile ? "video" : "image";

      if (!isVideoFile && !isImage(fileExtension)) {
        toast("Unsupported file type: $fileExtension");
        appStore.setLoading(false);
        return;
      }

      if (Rks.postdescriptor!["f_conten"] != null) {
        MultipartRequest multiPartRequest =
            await getMultiPartRequest('upload/${path}');

        multiPartRequest.files
            .add(await MultipartFile.fromPath(path, image.path));

        // if (Rks.postdescriptor!["thumbNail"] != null) {
        //   multiPartRequest.files.add(await MultipartFile.fromPath(
        //       "thumbNail", File(Rks.postdescriptor!["thumbNail"]).path));
        // }

        // Add thumbnail if exists (for videos)
        if (Rks.postdescriptor!["thumbNail"] != null) {
          final thumbnailFile = File(Rks.postdescriptor!["thumbNail"]);

          // Print thumbnail details
          print('🗂️ THUMBNAIL DETAILS:');
          print('Path: ${thumbnailFile.path}');
          print('Exists: ${await thumbnailFile.exists()}');
          print('Size: ${(await thumbnailFile.length()) / 1024} KB');

          multiPartRequest.files.add(await MultipartFile.fromPath(
              "thumbNail", File(Rks.postdescriptor!["thumbNail"]).path));
        }

        if (isprofile != null) {
          multiPartRequest.fields["profile"] = "set";
        }
        try {
          if (_tabController.index == 1) {
            multiPartRequest.fields["isprivate"] = "set";
            user["private"] = _tabController.index == 1;
          }
        } catch (e) {}

        if (Rks.postdescriptor!['describe']) {
          multiPartRequest.fields["title"] = Rks.postdescriptor!["title"] ?? "";

          multiPartRequest.fields["tags"] =
              """${List<String>.from(Rks.postdescriptor!["tags"])}""";

          multiPartRequest.fields["description"] =
              Rks.postdescriptor!["description"] ?? "";
          Rks.postdescriptor!["describe"] = false;
        }

        multiPartRequest.headers.addAll(buildHeaderTokens());

        print('📦 UPLOAD REQUEST DETAILS:');
        print('URL: ${multiPartRequest.url}');
        print('Headers: ${multiPartRequest.headers}');
        print('Fields: ${multiPartRequest.fields}');
        print('Files:');
        multiPartRequest.files.forEach((file) {
          print('  ${file.field}: ${file.filename} (${file.length} bytes)');
        });

        await sendMultiPartRequest(
          multiPartRequest,
          onSuccess: (data) async {
            if (data != null) {
              if ((data as String).isJson()) {
                data = json.decode(data) as Map<String, dynamic>?;
                user["${path}Id"] = "${data[path]?["_id"]}";
                print('Upload successful: ${user["${path}Id"]}');
                setState(() {
                  _uploadProgress = 0.0;
                  _isUploading = false;
                });
                appStore.setLoading(false);
              }
            }
          },
          onError: (error) {
            print('Upload error: $error');
            setState(() {
              _uploadProgress = 0.0;
              _isUploading = false;
            });
            toast(error.toString(), print: true);
          },
          onProgress: (int bytes, int totalBytes) {
            setState(() {
              _uploadProgress = bytes / totalBytes;
              _isUploading = true;
            });
          },
        ).catchError((e) {
          setState(() {
            _uploadProgress = 0.0;
            _isUploading = false;
          });
          print('Upload catch error: $e');
          toast(e.toString(), print: true);
        });
        Rks.initdesciptor();
      }
    }

    if (isprofile == null) {
      try {
        var value = await updateImages(user);

        var updatedList =
            (value.data as List).map((e) => e.toString()).toList();
        setState(() {
          if (_tabController.index == 1) {
            widget.currentUser.privates = updatedList;
          } else {
            widget.currentUser.images = updatedList;
          }
        });
        if (_tabController.index == 1) {
          appStore.setPrivates(updatedList);
        } else {
          appStore.setImages(updatedList);
        }
        return updatedList;
      } catch (e) {
        appStore.setLoading(false);
        myprint(e);
      }
    }
    appStore.setLoading(false);
    if (onfinish != null) {
      onfinish();
    }
    await Rks.update_current_user();

    setState(() {});
  }

  void onclickAddMedia(BuildContext context) async {
    myprint(_tabController.index);
    bool canUploadPhotos =
        _tabController.index == 1 || widget.currentUser.images!.length < 3;

    if (canUploadPhotos) {
      source(
        context,
      );
    } else {
      showInDialog(
        context,
        backgroundColor: whiteColor,
        contentPadding: EdgeInsets.zero,
        builder: (p0) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      "You can only add up to 3 contents in your public album !"
                          .tr()
                          .toString(),
                      style: TextStyle(
                          color: black,
                          fontSize: 12,
                          fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  AppButton(
                    child: Text("Cancel".tr(), style: secondaryTextStyle()),
                    elevation: 0,
                    onTap: () {
                      simulateScreenTap();
                    },
                  ).expand(),
                  16.width,
                  AppButton(
                    child: Text("ok".tr(),
                        style: boldTextStyle(color: primaryColor)),
                    elevation: 0,
                    onTap: () async {
                      simulateScreenTap();
                    },
                  ).expand(),
                ],
              ),
            ],
          ).paddingSymmetric(horizontal: 16, vertical: 24);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
//     _showCurrencyDialog(BuildContext context) {
//       final List<String> currencies = ['EUR'];
//       final List<String> packages = [
//         '1.0',
//         '10.0',
//         '20.0',
//       ];
//       String selectedCurrency = currencies[0];
//       String selectedPackage = packages[0];
//       showDialog(
//           context: context,
//           builder: (context) {
//             return AlertDialog(
//               title: Text('Enter Amount'),
//               content: StatefulBuilder(
//                 builder: (context, setState) {
//                   return Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         'Subscribe for £0.99/mo (first 3 months free).\n'
//                         'Peek at pics: £1 for 1, £10 for 11, £20 for 25.\n',
//                         style: TextStyle(fontSize: 16),
//                       ),
//                       DropdownButtonFormField<String>(
//                         value: selectedPackage,
//                         decoration: InputDecoration(
//                           labelText: 'Package',
//                           border: OutlineInputBorder(),
//                         ),
//                         items: packages.map((pack) {
//                           return DropdownMenuItem(
//                             value: pack,
//                             child: Text(pack),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           if (value != null) {
//                             setState(() {
//                               selectedPackage = value;
//                             });
//                           }
//                         },
//                       ),
//                       SizedBox(height: 16),
//                       DropdownButtonFormField<String>(
//                         value: selectedCurrency,
//                         decoration: InputDecoration(
//                           labelText: 'Currency',
//                           border: OutlineInputBorder(),
//                         ),
//                         items: currencies.map((currency) {
//                           return DropdownMenuItem(
//                             value: currency,
//                             child: Text(currency),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           if (value != null) {
//                             setState(() {
//                               selectedCurrency = value;
//                             });
//                           }
//                         },
//                       ),
//                     ],
//                   );
//                 },
//               ),
//               actions: [
//                 TextButton(
//                   child: Text('Cancel'),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//                 ElevatedButton(
//                   child: Text('Submit'),
//                   onPressed: () {
//                     // Build dynamic JSON transaction
//                     final transaction = {
//                       "amount": {
//                         "total": selectedPackage,
//                         "currency": selectedCurrency,
//                         "details": {
//                           "subtotal": selectedPackage,
//                           "shipping": "0",
//                           "shipping_discount": 0
//                         }
//                       },
//                       "description": "Peek access",
//                       "item_list": {
//                         "items": [
//                           {
//                             "name": "Peek Access",
//                             "quantity": 1,
//                             "price": selectedPackage,
//                             "currency": selectedCurrency
//                           }
//                         ],
//                         "shipping_address": {
//                           "recipient_name": "Raman Singh",
//                           "line1": "Delhi",
//                           "line2": "",
//                           "city": "Delhi",
//                           "country_code": "IN",
//                           "postal_code": "11001",
//                           "phone": "+00000000",
//                           "state": "Texas"
//                         }
//                       }
//                     };
//
//                     Navigator.pop(context);
//
//                     print("Transaction Json : ${transaction}");
//
//                     Navigator.of(context).push(MaterialPageRoute(
//                       builder: (BuildContext context) => PaypalCheckout(
//                         sandboxMode: true,
//                         clientId:
//                             "ATgQIC48zU9YSw8bkbo_dQ6FgoZilRg7xDK0eJFXofwUF0sFAUjCkbTWaZkYM7gD2bALBY0gUfnho9Za",
//                         secretKey:
//                             "EE14nX17oICVyUgn0nsIjJB2bB9BkUzmExVWivgNPjdcKjF5Uk0fEbCFcdjRnglvgyOv6-cd7d4SqGo6",
//                         returnURL: "com.porn.star.wannabe://paypal/return",
//                         cancelURL: "com.porn.star.wannabe://paypal/return",
//                         transactions: [transaction],
// /*
//                       const [
//                         {
//                           "amount": {
//                             "total": "1.00",
//                             "currency": "GBP",
//                             "details": {
//                               "subtotal": "1.00",
//                               "shipping": "0",
//                               "shipping_discount": 0
//                             }
//                           },
//                           "description": "Peek access",
//                           "item_list": {
//                             "items": [
//                               {
//                                 "name": "Peek Access",
//                                 "quantity": 1,
//                                 "price": "1.00",
//                                 "currency": "GBP"
//                               }
//                             ],
//                             "shipping_address": {
//                               "recipient_name": "Raman Singh",
//                               "line1": "Delhi",
//                               "line2": "",
//                               "city": "Delhi",
//                               "country_code": "IN",
//                               "postal_code": "11001",
//                               "phone": "+00000000",
//                               "state": "Texas"
//                             }
//                           }
//                         }
//                       ],
// */
//                         note: "PAYMENT_NOTE",
//                         onSuccess: (Map params) async {
//                           ScaffoldMessenger.of(context)
//                               .showSnackBar(SnackBar(content: Text(params.toString())));
//                           print("onSuccess: $params");
//                         },
//                         onError: (error) {
//                           print("onError: $error");
//                           ScaffoldMessenger.of(context)
//                               .showSnackBar(SnackBar(content: Text(error.toString())));
//                           Navigator.pop(context);
//                         },
//                         onCancel: () {
//                           print('cancelled:');
//                           ScaffoldMessenger.of(context)
//                               .showSnackBar(SnackBar(content: Text("cancelled")));
//                         },
//                       ),
//                     ));
//                   },
//                 ),
//               ],
//             );
//           });
//     }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 100,
        title: Text(
          "My posts".tr().toString(),
          style: TextStyle(color: primaryColor),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          color: primaryColor,
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          AnimatedOpacity(
            opacity: 1.0,
            duration: Duration(milliseconds: 5000),
            child: FloatingActionButton.extended(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              elevation: 0,
              heroTag: UniqueKey(),
              backgroundColor: white,
              onPressed: () async {
                onclickAddMedia(context);
              },
              label: Text(
                'Add',
                style: TextStyle(color: primaryColor),
              ),
              icon: "asset/icons/ic_add.png"
                  .iconImage2(size: 30, color: primaryColor),
            ),
          ),
        ],
        backgroundColor: white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryColor,
          tabs: [
            Tab(
              icon: "asset/icons/public.png"
                  .iconImage2(size: 30, color: primaryColor),
            ),
            Tab(
              icon: "asset/icons/private.png"
                  .iconImage2(size: 30, color: primaryColor),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              GridGallery(thelist: widget.currentUser.images!),
              Stack(
                children: [
                  GridGallery(thelist: widget.currentUser.privates!),
                  // Superposition floue (uniquement si _isBlurred est vrai)
                  if (_isBlurred)
                    Positioned.fill(
                      child: ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                          child: Container(
                            color: Colors.black.withOpacity(0.5),
                            child: Center(
                              child: ElasticIn(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "£1 per peek",
                                      style: TextStyle(
                                        color: whiteColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.lock_open,
                                          size: 40, color: Colors.white),
                                      onPressed: () {
                                        // _showCurrencyDialog(context);
                                        // setState(() {
                                        //   _isBlurred = false;
                                        // });
                                      },
                                    ),
                                  ],
                                ).paddingAll(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Progress indicator overlay - moved outside TabBarView
          if (_isUploading)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _uploadProgress,
                          backgroundColor: Colors.grey[300],
                          valueColor:
                              AlwaysStoppedAnimation<Color>(primaryColor),
                          strokeWidth: 6,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Uploading... ${(_uploadProgress * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
