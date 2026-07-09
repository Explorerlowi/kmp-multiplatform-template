package com.example.myapp.core.network

actual fun platformLog(tag: String, message: String) {
    println("[$tag] $message")
}
