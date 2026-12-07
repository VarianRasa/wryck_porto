import 'package:flutter/cupertino.dart';

abstract final class QuietEditorialIcons {
  static const appearance = CupertinoIcons.circle_lefthalf_fill;
  static const themeDark = CupertinoIcons.moon;
  static const themeLight = CupertinoIcons.sun_max;
  static const search = CupertinoIcons.search;
  static const clear = CupertinoIcons.clear;
  static const filter = CupertinoIcons.chevron_down;
  static const selected = CupertinoIcons.checkmark;
  static const back = CupertinoIcons.chevron_left;
  static const login = CupertinoIcons.arrow_right;
  static const externalLink = CupertinoIcons.arrow_up_right;
  static const preview = CupertinoIcons.eye;
  static const previewUnavailable = CupertinoIcons.eye_slash;
  static const maximize = CupertinoIcons.fullscreen;
  static const globe = CupertinoIcons.globe;
  static const location = CupertinoIcons.location;
  static const phone = CupertinoIcons.phone;
  static const email = CupertinoIcons.mail;
  static const copy = CupertinoIcons.doc_on_doc;
  static const profile = CupertinoIcons.person;
  static const link = CupertinoIcons.link;
  static const document = CupertinoIcons.doc_text;
  static const image = CupertinoIcons.photo;
  static const video = CupertinoIcons.play_rectangle;
  static const bullet = CupertinoIcons.chevron_right;
  static const checkCircle = CupertinoIcons.check_mark_circled;
  static const idea = CupertinoIcons.lightbulb;

  static IconData contactAction(String label) =>
      switch (label.trim().toLowerCase()) {
        'lokasi' || 'location' => location,
        'telepon' || 'phone' => phone,
        'email' => email,
        'linkedin' => profile,
        'cv' || 'resume' => document,
        _ => link,
      };
}
