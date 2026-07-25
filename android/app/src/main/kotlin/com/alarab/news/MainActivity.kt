package com.alarab.news

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var emailLinksChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        emailLinksChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EMAIL_LINKS_CHANNEL,
        ).apply {
            setMethodCallHandler { call, result ->
                if (call.method == GET_INITIAL_LINK) {
                    result.success(intent?.dataString)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.dataString?.let { link ->
            emailLinksChannel?.invokeMethod(ON_LINK, link)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        emailLinksChannel?.setMethodCallHandler(null)
        emailLinksChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    companion object {
        private const val EMAIL_LINKS_CHANNEL = "com.alarab.news/email_links"
        private const val GET_INITIAL_LINK = "getInitialLink"
        private const val ON_LINK = "onLink"
    }
}
