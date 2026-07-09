package com.example.myapp.core.util

actual object TimeProvider {
    actual fun currentTimeMillis(): Long = System.currentTimeMillis()
}
