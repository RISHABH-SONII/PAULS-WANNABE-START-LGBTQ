import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:ubuntu/Screens/UserAbout.dart';
import 'package:ubuntu/components/back_widget.dart';
import 'package:ubuntu/utils/colors.dart';
import 'package:ubuntu/utils/snackbar.dart';

class Gender extends StatefulWidget {
  final Map<String, dynamic> userData;

  Gender(this.userData);

  @override
  _GenderState createState() => _GenderState();
}

class _GenderState extends State<Gender> {
  bool maleMan = false;
  bool femaleWomen = false;
  bool transMan = false;
  bool transWomen = false;
  bool select = false;

  // bool male = false;
  // bool cis = false;
  // bool testes = false;
  // bool select = false;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      floatingActionButton: BackWidgetuser(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
      body: Stack(
        children: <Widget>[
          Padding(
            child: Text(
              "ME".tr().toString(),
              style: TextStyle(fontSize: 40),
            ),
            padding: EdgeInsets.only(left: 50, top: 120),
          ),
          100.height,
          Text(
            "You must click the requirements to become a member of Pr@wn St@r W@nn@be... Any attempt to "
                    "circumvent out very specific requirements will contravene out terms of service and result in immediate termination of your membership."
                .tr()
                .toString(),
            style: TextStyle(fontSize: 14),
          ).paddingOnly(top: 200, left: 50, right: 50, bottom: 50),
          // SizedBox(height: 20,),
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  height: 40,
                ),
                OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("MALE/MAN".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color: maleMan ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      maleMan = !maleMan;
                      femaleWomen = false;
                      transMan = false;
                      transWomen = false;
                    });
                  },
                ),
                SizedBox(
                  height: 10,
                ),
                OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("FEMALE/WOMEN".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color:
                                    femaleWomen ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      maleMan = false;
                      transMan = false;
                      transWomen = false;
                      femaleWomen = !femaleWomen;
                    });
                  },
                ),
                SizedBox(
                  height: 10,
                ),
                OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("TRANS-MAN".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color: transMan ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      maleMan = false;
                      femaleWomen = false;
                      transMan = !transMan;
                      transWomen = false;
                    });
                  },
                ),
                SizedBox(
                  height: 10,
                ),
                OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("TRANS-WOMEN".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color:
                                    transWomen ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      maleMan = false;
                      femaleWomen = false;
                      transMan = false;
                      transWomen = !transWomen;
                    });
                  },
                ),
                /*    10.height,
                OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("TRANS WOMEN".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color: cis ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      cis = !cis;
                    });
                  },
                ),*/
                10.height,
                /*  OutlinedButton(
                  child: Container(
                    height: MediaQuery.of(context).size.height * .065,
                    width: MediaQuery.of(context).size.width * .75,
                    child: Center(
                        child: Text("TESTES".tr().toString(),
                            style: TextStyle(
                                fontSize: 20,
                                color: testes ? primaryColor : secondryColor,
                                fontWeight: FontWeight.bold))),
                  ),
                  onPressed: () {
                    setState(() {
                      testes = !testes;
                    });
                  },
                ),*/
              ],
            ),
          ).paddingTop(110),
          // Padding(
          //   padding: const EdgeInsets.only(bottom: 100.0, left: 10),
          //   child: Align(
          //     alignment: Alignment.bottomCenter,
          //     child: ListTile(
          //       leading: Checkbox(
          //         activeColor: primaryColor,
          //         value: select,
          //         onChanged: (newValue) {
          //           setState(() {
          //             select = newValue!;
          //           });
          //         },
          //       ),
          //       title: Text("Show my gender on my profile".tr().toString()),
          //     ),
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: InkWell(
                onTap: (maleMan || femaleWomen || transMan || transWomen)
                    ? () {
                        var userGender;
                        userGender = {
                          'userGender': maleMan
                              ? "male"
                              : femaleWomen
                                  ? "female"
                                  : transMan
                                      ? "transMan"
                                      : "transWomen",
                          'showOnProfile': select
                        };

                        widget.userData.addAll(userGender);
                        print("UserGender on sign up ::: $userGender");
                        Navigator.push(
                            context,
                            CupertinoPageRoute(
                                builder: (context) =>
                                    UserAbout(widget.userData)));
                        // ads.disable(ad1);
                      }
                    : () {
                        CustomSnackbar.snackbar(
                            "Please select one".tr().toString(), context);
                      },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(25),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: (maleMan || femaleWomen || transMan || transWomen)
                          ? [
                              primaryColor.withOpacity(.5),
                              primaryColor.withOpacity(.8),
                              primaryColor,
                              primaryColor,
                            ]
                          : [white, white],
                    ), // No gradient if username is empty
                    color: (maleMan || femaleWomen || transMan || transWomen)
                        ? secondryColor
                        : primaryColor, // Fallback color for empty username
                  ),
                  height: MediaQuery.of(context).size.height * .065,
                  width: MediaQuery.of(context).size.width * .75,
                  child: Center(
                    child: Text(
                      "CONTINUE".tr().toString(),
                      style: TextStyle(
                        fontSize: 15,
                        color:
                            (maleMan || femaleWomen || transMan || transWomen)
                                ? white
                                : secondryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
