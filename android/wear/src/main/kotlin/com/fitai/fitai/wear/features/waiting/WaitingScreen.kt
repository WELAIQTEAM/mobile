package com.fitai.fitai.wear.features.waiting

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.tooling.preview.Preview
import androidx.wear.compose.material.MaterialTheme
import com.fitai.fitai.wear.ui.*

@Composable
fun WaitingScreen() {
    Screen {
        Spacer(Modifier.height(20.dp))
        Box(Modifier.size(64.dp).background(androidx.compose.ui.graphics.Color(0xFF28151F), CircleShape), contentAlignment = Alignment.Center) {
            Box(Modifier.size(width = 24.dp, height = 36.dp).border(2.dp, Pink, RoundedCornerShape(5.dp)), contentAlignment = Alignment.BottomCenter) {
                Box(Modifier.padding(bottom = 4.dp).size(width = 8.dp, height = 2.dp).background(Pink))
            }
        }
        Spacer(Modifier.height(15.dp))
        Label("Ждём тренировку\nс телефона", 18, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(10.dp))
        Label("Начните тренировку\nв приложении на телефоне", 13, color = Muted)
    }
}

@Preview(name = "Ожидание тренировки", device = "id:wearos_small_round")
@Composable
private fun WaitingScreenPreview() {
    MaterialTheme { WaitingScreen() }
}
