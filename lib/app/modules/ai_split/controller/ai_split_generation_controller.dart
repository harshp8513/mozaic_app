import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:speech_to_text/speech_to_text.dart';

class AiSplitGenerationController extends GetxController {
  final textFieldController = TextEditingController().obs;
  RxString searchText = ''.obs;
  RxBool enableViewSplitButton = false.obs;
  List<AIChatMessage> chatMessageList = <AIChatMessage>[].obs;
  RxBool isChatStart = false.obs;
  RxBool isTypingOnField = false.obs;

  sendFirstReplyFromAI() {
    chatMessageList.add(
      AIChatMessage(
        message: 'Great! lets get you setup to start building a split. What is it that you would like to split?',
        type: 'receive',
      ),
    );
  }

  sendSecondReplyFromAI() {
    chatMessageList.add(
      AIChatMessage(
        message: 'I have finished building the split for you, are you ready to view it?',
        type: 'receive',
      ),
    );
  }

  List<Map> options = [
    {
      'name': 'Create Split',
      'icon': AppImages.icUsers,
    },
    {
      'name': 'Budget Utilization',
      'icon': AppImages.icBudget,
    },
    {
      'name': 'RSVP Manage',
      'icon': AppImages.calendar,
    },
  ];
}

class AIChatMessage {
  final String type;
  final String message;

  const AIChatMessage({
    this.message = '',
    this.type = '',
  });
}
