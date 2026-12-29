package io.github.hoanqnguyen292.garanaavatar

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import io.github.hoanqnguyen292.garanaavatar.ui.AvatarApp
import io.github.hoanqnguyen292.garanaavatar.ui.AvatarTheme

class MainActivity : ComponentActivity() {
    private val viewModel: MainViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        setContent {
            AvatarTheme {
                AvatarApp(viewModel)
            }
        }
    }
}

