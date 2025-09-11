import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// You can change this to your provider package name
const PROVIDER_PACKAGE_NAME = 'com.yambro.provider';
const IOS_LINK_FOR_PARTNER = "https://apps.apple.com/in/app/handyman-";

var defaultPrimaryColor = Color.fromARGB(255, 0, 0, 0);

// const DOMAIN_URL = 'https://inquietude.adidome.com';
//TODO Commented by Imran
//const DOMAIN_URL = 'http://159.65.25.56:4000';
// const DOMAIN_URL = 'http://159.65.25.56:5000';
const DOMAIN_URL = 'http://159.65.25.56:8000';
// const debug_host = 'http://192.168.12.1';
// const debug_host = 'https://inquietude.adidome.com';
//TODO Commented by Imran
//const debug_host = 'http://159.65.25.56:4000';
// const debug_host = 'http://159.65.25.56:5000';
const debug_host = 'http://159.65.25.56:8000';

const BASE_URL = '${kReleaseMode ? DOMAIN_URL : debug_host}/api/';
const ONESIGNAL_APP_ID = '10b5b12c-1fbb-48e4-9199-b2a4baacc94d';
const ONESIGNAL_REST_KEY = "YmNhNjA0Y2QtMTIwYS00MjIwLTk0NTEtYWQ5OGUyMzg5Mzhh";
const ONESIGNAL_CHANNEL_ID = "265180d4-0e4b-4d73-8be3-91a0d2eacf03";
const ONESIGNAL_CHANNEL_NAME = "Roar Beauty";
const ONESIGNAL_CHANNEL_DESCRIPTION = "Roar Beauty channel";

const TERMS_CONDITION_URL =
    'https://thenastycollectorsnastycollection.com/next-gen-dates-app/';
const UPDATED_PRIVACY_POLICY_URL = "https://thenastycollectorsnastycollection.com/next-gen-dates-policies/";
const PRIVACY_POLICY_URL =
    'https://thenastycollectorsnastycollection.com/next-gen-dates-app/';
const HELP_SUPPORT_URL = 'https://iqonic.desky.support/';
const PURCHASE_URL = 'http://yambro.adidome.com';

DateTime todayDate = DateTime(2023, 05, 27);
