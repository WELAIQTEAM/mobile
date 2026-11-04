package com.fitai.fitai.wear.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material.Text
import androidx.wear.compose.material.TimeText

val Background = Color(0xFF0C0C10)
val Surface = Color(0xFF1B1B22)
val Muted = Color(0xFFB7B1BE)
val Pink = Color(0xFFED829E)
val ButtonColor = Color(0xFF303039)

@Composable
fun Screen(content: @Composable ColumnScope.() -> Unit) {
    Box(Modifier.fillMaxSize().background(Background)) {
        Column(
            modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState())
                .padding(start = 16.dp, end = 16.dp, top = 30.dp, bottom = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            content = content,
        )
        TimeText()
    }
}

@Composable
fun Label(text: String, size: Int, color: Color = Color.White, weight: FontWeight = FontWeight.Normal, align: TextAlign = TextAlign.Center, modifier: Modifier = Modifier) {
    Text(text = text, modifier = modifier, color = color, fontSize = size.sp, lineHeight = (size + 3).sp, fontWeight = weight, textAlign = align)
}

@Composable
fun Action(text: String, onClick: () -> Unit, color: Color = Surface, modifier: Modifier = Modifier) {
    Box(modifier.heightIn(min = 40.dp).background(color, RoundedCornerShape(24.dp)).clickable(onClick = onClick).padding(horizontal = 12.dp, vertical = 8.dp), contentAlignment = Alignment.Center) {
        Label(text, 14, weight = FontWeight.SemiBold)
    }
}
