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
import com.fitai.fitai.wear.ui.*
import java.util.Locale

@Composable
fun WorkoutScreen(
    state: WorkoutViewState,
    onWeight: (Int) -> Unit,
    onRepetitions: (Int) -> Unit,
    onDuration: (Int) -> Unit,
    onDistance: (Int) -> Unit,
    onLog: () -> Unit,
) {
    val current = state.current ?: return
    Screen(bottomAction = { Action("Записать подход", onLog, modifier = Modifier.fillMaxWidth()) }) {
        Label(current.exercise.exerciseId, 17, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(4.dp))
        Label("Подход ${current.number} из ${current.total}", 12, Muted)
        val set = current.set
        if (set.minReps != null && set.maxReps != null && set.minReps != set.maxReps) {
            Label("План: ${set.minReps}–${set.maxReps} повт.", 12, Muted)
        }
        Spacer(Modifier.height(10.dp))
        state.weight?.let { Counter("Вес, кг", formatNumber(it), onWeight) }
        state.repetitions?.let { Counter("Повторы", it.toString(), onRepetitions) }
        state.duration?.let { Counter("Время, с", it.toString(), onDuration) }
        state.distance?.let { Counter("Дистанция, м", formatNumber(it), onDistance) }
        if (state.weight == null && state.repetitions == null && state.duration == null && state.distance == null) {
            Label("Целевые значения не указаны", 12, Muted)
        }
    }
}

@Composable
private fun Counter(title: String, value: String, onChange: (Int) -> Unit) {
    Row(
        Modifier.fillMaxWidth().padding(vertical = 3.dp).background(Surface, RoundedCornerShape(18.dp)).padding(4.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
    ) {
        Action("−", { onChange(-1) }, ButtonColor)
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Label(title, 11, Muted)
            Label(value, 20, weight = FontWeight.Bold)
        }
        Action("+", { onChange(1) }, ButtonColor)
    }
}

@Composable
fun RestScreen(state: WorkoutViewState, onNext: () -> Unit) {
    Screen(bottomAction = { Action("Следующий подход", onNext, modifier = Modifier.fillMaxWidth()) }) {
        Label("Отдых", 17, weight = FontWeight.SemiBold)
        Label(String.format(Locale.ROOT, "%02d:%02d", state.restSeconds / 60, state.restSeconds % 60), 48, weight = FontWeight.SemiBold)
        Label("Записано: ${state.logged}", 12, Muted)
    }
}

@Composable
fun FinishedScreen(state: WorkoutViewState, onDone: () -> Unit) {
    Screen {
        Label("Тренировка завершена", 15, weight = FontWeight.SemiBold)
        Label(state.title, 13, Muted)
        Spacer(Modifier.height(10.dp))
        if (state.summary.isEmpty()) Label("Нет записанных подходов", 12, Muted)
        state.summary.forEach { summary ->
            Column(Modifier.fillMaxWidth().padding(vertical = 3.dp)) {
                Label(summary.exercise, 12, weight = FontWeight.SemiBold, align = TextAlign.Start)
                summary.details.forEach { Label(it, 11, Muted, align = TextAlign.Start) }
                Spacer(Modifier.height(4.dp))
                Box(Modifier.fillMaxWidth().height(1.dp).background(ButtonColor))
            }
        }
        Spacer(Modifier.height(10.dp))
        Action("Готово", onDone, modifier = Modifier.fillMaxWidth())
    }
}
