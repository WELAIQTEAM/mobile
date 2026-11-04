package com.fitai.fitai.wear.features.workout

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.viewinterop.AndroidView
import androidx.wear.compose.material.MaterialTheme
import android.graphics.drawable.PictureDrawable
import android.widget.ImageView
import com.caverock.androidsvg.SVG
import com.fitai.fitai.wear.R
import com.fitai.fitai.wear.ui.*
import java.util.Locale

@Composable
fun WorkoutScreen(state: WorkoutViewState, onWeight: (Int) -> Unit, onRepetitions: (Int) -> Unit, onLog: () -> Unit) {
    Screen {
        Label("Жим штанги лёжа", 17, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(4.dp))
        Label("Подход ${state.set} из 4", 12, Muted)
        Spacer(Modifier.height(10.dp))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Counter("Вес, кг", state.weight, onWeight, Modifier.weight(1f))
            Counter("Повторы", state.repetitions, onRepetitions, Modifier.weight(1f))
        }
        Spacer(Modifier.height(12.dp))
        Action("Log set", onLog, androidx.compose.ui.graphics.Color(0xFFBE1644), Modifier.fillMaxWidth())
    }
}

@Composable
private fun Counter(title: String, value: Int, onChange: (Int) -> Unit, modifier: Modifier = Modifier) {
    Column(modifier.background(Surface, RoundedCornerShape(18.dp)).padding(3.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Label(title, 12, Muted)
        Label(value.toString(), 34, weight = FontWeight.Bold)
        Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            Action("−", { onChange(-1) }, ButtonColor, Modifier.weight(1f))
            Action("+", { onChange(1) }, ButtonColor, Modifier.weight(1f))
        }
    }
}

@Composable
fun RestScreen(state: WorkoutViewState, onAdd: () -> Unit, onNext: () -> Unit) {
    Screen {
        Label("Жим штанги лёжа", 17, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(10.dp))
        Label("Отдых", 13, Pink, FontWeight.SemiBold)
        Label(String.format(Locale.ROOT, "%02d:%02d", state.restSeconds / 60, state.restSeconds % 60), 48, weight = FontWeight.SemiBold)
        Label("Записано: ${state.loggedWeight} кг × ${state.loggedRepetitions}", 12, Muted)
        Spacer(Modifier.height(8.dp))
        Action("+30 с", onAdd, ButtonColor)
        Spacer(Modifier.height(12.dp))
        Action("Начать раньше", onNext, modifier = Modifier.fillMaxWidth())
    }
}

@Composable
fun FinishedScreen(onDone: () -> Unit) {
    Screen {
        Label("Тренировка завершена", 15, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(10.dp))
        SummaryRow("Жим штанги лёжа", "80 кг × 8 / 7 / 7 / 6")
        SummaryRow("Тяга верхнего блока", "45 кг × 10 / 10 / 10")
        SummaryRow("Жим гантелей сидя", "16 кг / рука × 10 / 10 / 10")
        SummaryRow("Планка", "40 / 40 / 40 с")
        Spacer(Modifier.height(8.dp))
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(7.dp)) {
            AndroidView(
                modifier = Modifier.size(16.dp),
                factory = { context ->
                    ImageView(context).apply {
                        setLayerType(android.view.View.LAYER_TYPE_SOFTWARE, null)
                        setImageDrawable(PictureDrawable(SVG.getFromResource(context, R.raw.sync_spinner).renderToPicture()))
                    }
                },
            )
            Label("Синхронизация…", 12, Muted)
        }
        Spacer(Modifier.height(10.dp))
        Action("Готово", onDone, modifier = Modifier.fillMaxWidth())
    }
}

@Composable
private fun SummaryRow(title: String, detail: String) {
    Column(Modifier.fillMaxWidth().padding(vertical = 3.dp)) {
        Label(title, 12, weight = FontWeight.SemiBold, align = TextAlign.Start)
        Label(detail, 11, Muted, align = TextAlign.Start)
        Spacer(Modifier.height(4.dp))
        Box(Modifier.fillMaxWidth().height(1.dp).background(ButtonColor))
    }
}

@Preview(name = "Текущий подход", device = "id:wearos_small_round")
@Composable
private fun WorkoutScreenPreview() {
    MaterialTheme {
        WorkoutScreen(
            state = WorkoutViewState(set = 2),
            onWeight = {},
            onRepetitions = {},
            onLog = {},
        )
    }
}

@Preview(name = "Отдых", device = "id:wearos_small_round")
@Composable
private fun RestScreenPreview() {
    MaterialTheme {
        RestScreen(state = WorkoutViewState(), onAdd = {}, onNext = {})
    }
}

@Preview(name = "Тренировка завершена", device = "id:wearos_small_round")
@Composable
private fun FinishedScreenPreview() {
    MaterialTheme { FinishedScreen(onDone = {}) }
}
