import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/rive_assets.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/ai_split/controller/ai_split_generation_controller.dart';
import 'package:mozaic/app/modules/ai_split/widget/animate_boarder.dart';
import 'package:mozaic/app/modules/ai_split/widget/messages_widget.dart';
import 'package:mozaic/app/modules/splits/views/splits_builder_view.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rive/rive.dart' as rive;
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class AiSplitGenerationView extends StatefulWidget {
  const AiSplitGenerationView({super.key});

  @override
  State<AiSplitGenerationView> createState() => _AiSplitGenerationViewState();
}

class _AiSplitGenerationViewState extends State<AiSplitGenerationView> with SingleTickerProviderStateMixin {
  AiSplitGenerationController aiSplitGenerationController = Get.put(AiSplitGenerationController());
  rive.Artboard? riveArtboard;
  rive.SMIBool? isListening;
  rive.SMIBool? isHover;

  late AnimationController _controller;
  late Animation<double>? animatedValue;

  final List<Color> combinedColors = [
    Color(0xFFBC82F3).withOpacity(0.3),
    Color(0xFFF5B9EA).withOpacity(0.3),
    Color(0xFF8D99FF).withOpacity(0.3),
    Color(0xFFAA6EEE).withOpacity(0.3),
    Color(0xFFFF6778).withOpacity(0.3),
    Color(0xFFFFBA71).withOpacity(0.3),
    Color(0xFFC686FF).withOpacity(0.3),
  ];

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  void listenForPermissions() async {
    final status = await Permission.microphone.status;
    switch (status) {
      case PermissionStatus.denied:
        requestForPermission();
        break;
      case PermissionStatus.granted:
        break;
      case PermissionStatus.limited:
        break;
      case PermissionStatus.permanentlyDenied:
        break;
      case PermissionStatus.restricted:
        break;
      case PermissionStatus.provisional:
      // TODO: Handle this case.
    }
  }

  Future<void> requestForPermission() async {
    await Permission.microphone.request();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
  }

  void _startListening() async {
    _lastWords = '';
    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 30),
      localeId: 'en_En',
      listenOptions: SpeechListenOptions(
        cancelOnError: false,
        partialResults: true,
        listenMode: ListenMode.confirmation,
      ),
    );
    setState(() {});
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.recognizedWords.trim().isEmpty) return;

    if (result.finalResult) {
      _lastWords = result.recognizedWords;  // Remove concatenation with previous text
      // aiSplitGenerationController.textFieldController.value.text = _lastWords;
      // aiSplitGenerationController.searchText.value = aiSplitGenerationController.textFieldController.value.text;
    } else {
      aiSplitGenerationController.textFieldController.value.text = result.recognizedWords;  // Use only current result
      aiSplitGenerationController.searchText.value = aiSplitGenerationController.textFieldController.value.text;
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    FireBaseAnalytics.logEvent(page: 'AiSplitGenerationView');

    listenForPermissions();
    if (!_speechEnabled) {
      _initSpeech();
    }
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);

    animatedValue = Tween<double>(begin: 10, end: 17).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
    rootBundle.load(RiveAssets.orbAI).then((data) async {
      try {
        final file = rive.RiveFile.import(data);
        final artBoard = file.mainArtboard;
        var controller = rive.StateMachineController.fromArtboard(
          artBoard,
          'default',
        );
        if (controller != null) {
          artBoard.addController(controller);
          isHover = controller.findInput<bool>('hover') as rive.SMIBool?;
          isListening = controller.findInput<bool>('listening') as rive.SMIBool?;
          isListening!.value = false;
          isHover!.value = true;
          controller.findSMI('hover');
          var colorInput = controller.findSMI('color');
          if (colorInput != null && colorInput is rive.SMINumber) {
            rive.SMINumber smiColor = colorInput;
            smiColor.value = 8;
          }
        }
        setState(() => riveArtboard = artBoard);
      } catch (e) {
        // print(e);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        disposeKeyboard();
      },
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
            painter: SmoothGlowPainter(
              colors: combinedColors,
              rotation: _controller.value * 2 * pi,
              value: animatedValue?.value ?? 12,
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Image.asset(
                    AppImages.aiBackShadow,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Obx(
                        () => !aiSplitGenerationController.isChatStart.value
                        ? Column(
                      children: [
                        SizedBox(height: 80.0.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppImages.aiStars,
                                  color: Colors.white,
                                  height: 26.0,
                                  width: 26.0,
                                ),
                                SizedBox(width: 5.0.h),
                                Text(
                                  'mozi'.tr,
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 20.sp,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                              },
                              child: Icon(
                                CupertinoIcons.clear_thick,
                                size: 24.0,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 35.0.h),
                        SizedBox(
                          height: 160.0.h,
                          width: 160.0.w,
                          child: riveArtboard != null ? rive.Rive(artboard: riveArtboard!) : const SizedBox(),
                        ),
                        SizedBox(height: 35.0.h),
                        Text(
                          'needHelpWithAnything'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 25.sp,
                          ),
                        ),
                        SizedBox(height: 8.0.h),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Text(
                            'moziDescription'.tr,
                            textAlign: TextAlign.center,
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 14.sp,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                        ),
                      ],
                    )
                        : SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 80.0.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    AppImages.aiStars,
                                    color: Colors.white,
                                    height: 26.0,
                                    width: 26.0,
                                  ),
                                  SizedBox(width: 5.0.h),
                                  Text(
                                    'mozi'.tr,
                                    style: interTextStyle.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 20.sp,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Get.back();
                                },
                                child: Icon(
                                  CupertinoIcons.clear_thick,
                                  size: 24.0,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 35.0.h),
                          ListView.builder(
                            itemCount: aiSplitGenerationController.chatMessageList.length,
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) => aiSplitGenerationController.chatMessageList[index].type == 'send'
                                ? sendMessage(
                              message: aiSplitGenerationController.chatMessageList[index].message,
                              image:
                              'https://images.unsplash.com/photo-1552058544-f2b08422138a?q=80&w=1599&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                            )
                                : receiveMessage(
                              message: aiSplitGenerationController.chatMessageList[index].message,
                              image:
                              'https://images.unsplash.com/photo-1552058544-f2b08422138a?q=80&w=1599&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                            ),
                          ),
                          SizedBox(height: 35.0.h),
                          aiSplitGenerationController.enableViewSplitButton.value
                              ? CustomButton(
                            onPressed: () {
                              Get.to(SplitBuilderView());
                            },
                            buttonLabel: '',
                            //backgroundColor: Colors.transparent,
                            borderSide: const BorderSide(width: 0),
                            elevation: 0,
                            child: Text(
                              'viewSplitNow'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16,
                                color: AppColors.appWhiteColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                              : const SizedBox(),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: EdgeInsets.only(bottom: 25.0),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBackground,
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: Color(0xFF364670),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Color(0xFF2A334C),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20.0),
                                topRight: Radius.circular(20.0),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20.0),
                                topRight: Radius.circular(20.0),
                              ),
                              child: ListView.builder(
                                itemCount: aiSplitGenerationController.options.length,
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 7.0),
                                itemBuilder: (context, index) => GestureDetector(
                                  onTap: () {
                                    if (aiSplitGenerationController.chatMessageList.isEmpty) {
                                      if (index == 0) {
                                        aiSplitGenerationController.chatMessageList.add(
                                          AIChatMessage(
                                            message: 'I want to make a split',
                                            type: 'send',
                                          ),
                                        );
                                        disposeKeyboard();
                                        aiSplitGenerationController.isChatStart.value = true;
                                        aiSplitGenerationController.sendFirstReplyFromAI();
                                      }
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10.0),
                                    margin: EdgeInsets.only(right: index != aiSplitGenerationController.options.length - 1 ? 6.0 : 0),
                                    decoration: BoxDecoration(
                                        color: Color(0xFF1D2335),
                                        border: Border.all(color: Color(0xFF364670)),
                                        borderRadius: BorderRadius.circular(50.0)),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          aiSplitGenerationController.options[index]['icon'],
                                          height: 22.0,
                                          width: 22.0,
                                        ),
                                        SizedBox(width: 8.0),
                                        Text(
                                          aiSplitGenerationController.options[index]['name'],
                                          style: interTextStyle.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14.sp,
                                            color: AppColors.whiteColor,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Obx(
                                () => CustomTextFormField(
                              controller: aiSplitGenerationController.textFieldController.value,
                              hintText: 'Ask Mozi Anything...',
                              hintStyle: interTextStyle.copyWith(
                                color: AppColors.secondaryTextColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 16.sp,
                              ),
                              errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8.h)),
                                borderSide: BorderSide(width: 0.w, color: AppColors.dividerColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8.h)),
                                borderSide: BorderSide(width: 0.w, color: AppColors.dividerColor),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8.h)),
                                borderSide: BorderSide(width: 0.w, color: AppColors.dividerColor),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8.h)),
                                borderSide: BorderSide(width: 0.w, color: AppColors.dividerColor),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8.h)),
                                borderSide: BorderSide(width: 0.w, color: AppColors.dividerColor),
                              ),
                              textStyle: interTextStyle.copyWith(
                                color: AppColors.secondaryTextColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 16.sp,
                              ),
                              maxLines: 3,
                              minLines: 1,
                              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
                              onChanged: (value) {
                                aiSplitGenerationController.searchText.value = value;
                                aiSplitGenerationController.textFieldController.value.text = value;
                                if (value.isNotEmpty) {
                                  aiSplitGenerationController.isTypingOnField.value = true;
                                  isHover?.value = false;
                                  isListening?.value = true;
                                } else {
                                  aiSplitGenerationController.isTypingOnField.value = false;
                                  isHover?.value = true;
                                  isListening?.value = false;
                                }
                              },
                              suffixIcon: Container(
                                margin: EdgeInsets.all(9.0),
                                decoration: BoxDecoration(
                                  color: Color(0xFF6154FD),
                                  shape: BoxShape.circle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(6.0),
                                  child: Obx(
                                        () => GestureDetector(
                                      onTap: () {
                                        if (aiSplitGenerationController.searchText.value.isEmpty) {
                                          if (_speechToText.isNotListening) {
                                            print("1");
                                            HapticFeedback.mediumImpact();
                                            isHover?.value = false;
                                            isListening?.value = true;
                                            _startListening();
                                          } else {
                                            print("2");
                                            HapticFeedback.mediumImpact();
                                            isHover?.value = true;
                                            isListening?.value = false;
                                            _stopListening();
                                          }
                                        } else {
                                          print("3");
                                          _stopListening();
                                          HapticFeedback.mediumImpact();
                                          isHover?.value = true;
                                          isListening?.value = false;
                                          aiSplitGenerationController.chatMessageList.add(
                                            AIChatMessage(
                                              message: aiSplitGenerationController.textFieldController.value.text,
                                              type: 'send',
                                            ),
                                          );
                                          disposeKeyboard();
                                          if (aiSplitGenerationController.chatMessageList.length > 2) {
                                            aiSplitGenerationController.sendSecondReplyFromAI();
                                            aiSplitGenerationController.enableViewSplitButton.value = true;
                                          } else {
                                            aiSplitGenerationController.sendFirstReplyFromAI();
                                          }
                                          aiSplitGenerationController.isChatStart.value = true;
                                          aiSplitGenerationController.searchText.value = '';
                                          aiSplitGenerationController.textFieldController.value.clear();
                                        }
                                      },
                                      child: Image.asset(
                                        aiSplitGenerationController.searchText.value.isEmpty ? AppImages.icMic : AppImages.icSend,
                                        color: Colors.white,
                                        height: 12.0,
                                        width: 10.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  AppImages.icMagicStick,
                                  height: 10.0,
                                  width: 10.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
