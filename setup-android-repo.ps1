# Automatisch gegenereerd setup-script voor Windows PowerShell
# Project: MijnApp (com.voorbeeld.app)
# Schrijft alle bestanden als UTF-8 zonder BOM en voorkomt $-expansie via single-quoted here-strings.

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Write-ProjectFile {
    param(
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [Parameter(Mandatory = $true)][string]$Content
    )
    $fullPath = Join-Path (Get-Location) $RelativePath
    $dir = Split-Path -Parent $fullPath
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $Content, $utf8NoBom)
    Write-Host "Aangemaakt: $RelativePath" -ForegroundColor Green
}

# .github/workflows/build-apk.yml
$content = @'
name: Build Android APK

on:
  push:
    branches: [ "main" ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          java-version: "17"
          distribution: "temurin"
          cache: "gradle"

      - name: Setup Gradle
        uses: gradle/actions/setup-gradle@v4

      - name: Ensure Gradle wrapper exists
        run: |
          if [ ! -f "./gradlew" ]; then
            gradle wrapper --gradle-version 8.9
          fi
          chmod +x ./gradlew

      - name: Assemble debug APK
        run: ./gradlew assembleDebug

      - name: Upload APK artifact
        uses: actions/upload-artifact@v4
        with:
          name: app-debug-apk
          path: app/build/outputs/apk/debug/app-debug.apk
'@
Write-ProjectFile -RelativePath ".github\workflows\build-apk.yml" -Content $content

# settings.gradle.kts
$content = @'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "MijnApp"
include(":app")
'@
Write-ProjectFile -RelativePath "settings.gradle.kts" -Content $content

# build.gradle.kts
$content = @'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false
}
'@
Write-ProjectFile -RelativePath "build.gradle.kts" -Content $content

# gradle.properties
$content = @'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
'@
Write-ProjectFile -RelativePath "gradle.properties" -Content $content

# app/build.gradle.kts
$content = @'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

android {
    namespace = "com.voorbeeld.app"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.voorbeeld.app"
        minSdk = 24
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        compose = true
    }
}

dependencies {
    val composeBom = platform("androidx.compose:compose-bom:2024.12.01")
    implementation(composeBom)
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.material3:material3")
}
'@
Write-ProjectFile -RelativePath "app\build.gradle.kts" -Content $content

# app/src/main/AndroidManifest.xml
$content = @'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <application
        android:allowBackup="true"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>

</manifest>
'@
Write-ProjectFile -RelativePath "app\src\main\AndroidManifest.xml" -Content $content

# app/src/main/res/values/strings.xml
$content = @'
<resources>
    <string name="app_name">MijnApp</string>
</resources>
'@
Write-ProjectFile -RelativePath "app\src\main\res\values\strings.xml" -Content $content

# app/src/main/java/com/voorbeeld/app/MainActivity.kt
$content = @'
package com.voorbeeld.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize()) {
                    Box(contentAlignment = Alignment.Center) {
                        Text("Hallo vanaf GitHub Actions")
                    }
                }
            }
        }
    }
}
'@
Write-ProjectFile -RelativePath "app\src\main\java\com\voorbeeld\app\MainActivity.kt" -Content $content

Write-Host ""
Write-Host "Klaar! Alle bestanden zijn aangemaakt." -ForegroundColor Cyan
Write-Host "Workflow aanwezig:" (Test-Path ".github\workflows\build-apk.yml")
Write-Host "Volgende stap: git init && git branch -M main && git add . && git commit -m ""Init Android project"""