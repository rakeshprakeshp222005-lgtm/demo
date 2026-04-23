package com.example.shieldher

import android.content.Intent
import android.net.Uri
import android.telephony.SmsManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val smsChannel = "shieldher/sms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, smsChannel).setMethodCallHandler { call, result ->
            if (call.method == "sendSms") {
                try {
                    val message = call.argument<String>("message").orEmpty()
                    val recipients = call.argument<List<String>>("recipients").orEmpty()
                    val smsManager = SmsManager.getDefault()
                    recipients.forEach { number ->
                        if (number.isNotBlank()) {
                            smsManager.sendTextMessage(number, null, message, null, null)
                        }
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.error("SMS_ERROR", e.message, null)
                }
            } else if (call.method == "makeCall") {
                try {
                    val number = call.argument<String>("number").orEmpty()
                    if (number.isNotBlank()) {
                        val callIntent = Intent(Intent.ACTION_CALL)
                        callIntent.data = Uri.parse("tel:$number")
                        startActivity(callIntent)
                        result.success(true)
                    } else {
                        result.error("CALL_ERROR", "Number is empty", null)
                    }
                } catch (e: Exception) {
                    result.error("CALL_ERROR", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
