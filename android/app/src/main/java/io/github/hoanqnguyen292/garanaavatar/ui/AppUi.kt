package io.github.hoanqnguyen292.garanaavatar.ui

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.annotation.StringRes
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.Crossfade
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.hoanqnguyen292.garanaavatar.AppIconPreset
import io.github.hoanqnguyen292.garanaavatar.BuildConfig
import io.github.hoanqnguyen292.garanaavatar.CaptchaPrompt
import io.github.hoanqnguyen292.garanaavatar.CropSession
import io.github.hoanqnguyen292.garanaavatar.LegalTexts
import io.github.hoanqnguyen292.garanaavatar.MainViewModel
import io.github.hoanqnguyen292.garanaavatar.Native
import io.github.hoanqnguyen292.garanaavatar.R
import io.github.hoanqnguyen292.garanaavatar.ReleaseInfo
import io.github.hoanqnguyen292.garanaavatar.UpdateStatus
import kotlinx.coroutines.delay
import top.yukonga.miuix.kmp.basic.Button
import top.yukonga.miuix.kmp.basic.ButtonDefaults
import top.yukonga.miuix.kmp.basic.Card
import top.yukonga.miuix.kmp.basic.Icon
import top.yukonga.miuix.kmp.basic.IconButton
import top.yukonga.miuix.kmp.basic.InfiniteProgressIndicator
import top.yukonga.miuix.kmp.basic.RadioButton
import top.yukonga.miuix.kmp.basic.Scaffold
import top.yukonga.miuix.kmp.basic.SmallTitle
import top.yukonga.miuix.kmp.basic.Switch
import top.yukonga.miuix.kmp.basic.Text
import top.yukonga.miuix.kmp.basic.TextButton
import top.yukonga.miuix.kmp.basic.TextField
import top.yukonga.miuix.kmp.icon.MiuixIcons
import top.yukonga.miuix.kmp.icon.extended.ChevronBackward
import top.yukonga.miuix.kmp.icon.extended.ChevronForward
import top.yukonga.miuix.kmp.icon.extended.Contacts
import top.yukonga.miuix.kmp.icon.extended.Copy
import top.yukonga.miuix.kmp.icon.extended.Edit
import top.yukonga.miuix.kmp.icon.extended.Hide
import top.yukonga.miuix.kmp.icon.extended.Info
import top.yukonga.miuix.kmp.icon.extended.Link
import top.yukonga.miuix.kmp.icon.extended.Lock
import top.yukonga.miuix.kmp.icon.extended.Ok
import top.yukonga.miuix.kmp.icon.extended.Photos
import top.yukonga.miuix.kmp.icon.extended.Settings
import top.yukonga.miuix.kmp.icon.extended.Show
import top.yukonga.miuix.kmp.icon.extended.Theme
import top.yukonga.miuix.kmp.overlay.OverlayDialog
import top.yukonga.miuix.kmp.theme.MiuixTheme
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.sin

private const val SOURCE_URL = "https://github.com/Hoanqnguyen292/Garana-Avatar-Changer"

private enum class LegalDocument {
    Privacy,
    License,
}

private enum class AppScreen {
    Home,
    Settings,
    Legal,
    Crop,
}

@Composable
private fun Modifier.pressClickable(
    enabled: Boolean = true,
    role: Role? = null,
    onClick: () -> Unit,
): Modifier {
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed && enabled) 0.96f else 1f,
        animationSpec = spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessMedium),
        label = "pressScale",
    )
    return this
        .graphicsLayer {
            scaleX = scale
            scaleY = scale
        }
        .clickable(
            interactionSource = interactionSource,
            indication = LocalIndication.current,
            enabled = enabled,
            role = role,
            onClick = onClick,
        )
}

@Composable
private fun Modifier.reveal(
    visible: Boolean,
    delayMillis: Int = 0,
    offsetY: Dp = 14.dp,
): Modifier {
    val progress by animateFloatAsState(
        targetValue = if (visible) 1f else 0f,
        animationSpec = tween(
            durationMillis = 420,
            delayMillis = delayMillis,
            easing = FastOutSlowInEasing,
        ),
        label = "reveal",
    )
    return this.graphicsLayer {
        alpha = progress
        translationY = (1f - progress) * offsetY.toPx()
    }
}

@Composable
fun AvatarApp(
    vm: MainViewModel,
    themeMode: AppThemeMode = AppThemeMode.System,
    onThemeModeChange: (AppThemeMode) -> Unit = {},
    appIcon: AppIconPreset = AppIconPreset.Default,
    onAppIconChange: (AppIconPreset) -> Unit = {},
) {
    val colors = MiuixTheme.colorScheme
    val context = LocalContext.current
    val uriHandler = LocalUriHandler.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val focusManager = LocalFocusManager.current
    val passwordFocus = remember { FocusRequester() }
    var passwordVisible by rememberSaveable { mutableStateOf(false) }
    var showSettings by rememberSaveable { mutableStateOf(false) }
    var legalDocument by rememberSaveable { mutableStateOf<LegalDocument?>(null) }

    val openUrl: (String) -> Unit = { url ->
        if (url.isNotBlank()) {
            try {
                uriHandler.openUri(url)
            } catch (_: Exception) {
                // No browser available; ignore.
            }
        }
    }

    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) vm.onImagePicked(uri)
    }
    val launchPicker: () -> Unit = {
        if (!vm.busy && !vm.imageBusy) {
            try {
                picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
            } catch (_: ActivityNotFoundException) {
                vm.reportPickerError()
            }
        }
    }
    val controlsEnabled = !vm.busy && !vm.imageBusy

    BackHandler(
        enabled = vm.cropSession != null || legalDocument != null || showSettings,
    ) {
        when {
            vm.cropSession != null -> vm.cancelCrop()
            legalDocument != null -> legalDocument = null
            showSettings -> showSettings = false
        }
    }

    val homeListState = rememberLazyListState()
    var contentEntered by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        contentEntered = true
    }
    val screen = when {
        vm.cropSession != null -> AppScreen.Crop
        legalDocument != null -> AppScreen.Legal
        showSettings -> AppScreen.Settings
        else -> AppScreen.Home
    }

    ScaffoldContainer {
        AnimatedContent(
            targetState = screen,
            modifier = Modifier
                .fillMaxSize()
                .padding(it),
            transitionSpec = {
                val forward = targetState.ordinal > initialState.ordinal
                val enter = slideInHorizontally(
                    animationSpec = tween(durationMillis = 300, easing = FastOutSlowInEasing),
                    initialOffsetX = { width -> if (forward) width / 5 else -width / 5 },
                ) + fadeIn(animationSpec = tween(durationMillis = 220, delayMillis = 30))
                val exit = slideOutHorizontally(
                    animationSpec = tween(durationMillis = 220, easing = FastOutSlowInEasing),
                    targetOffsetX = { width -> if (forward) -width / 8 else width / 8 },
                ) + fadeOut(animationSpec = tween(durationMillis = 150))
                enter togetherWith exit
            },
            label = "screenTransition",
        ) { target ->
            Box(modifier = Modifier.fillMaxSize()) {
                when (target) {
                    AppScreen.Crop -> {
                        val cropSession = vm.cropSession
                        if (cropSession != null) {
                            CropScreen(
                                vm = vm,
                                session = cropSession,
                                modifier = Modifier
                                    .align(Alignment.TopCenter)
                                    .fillMaxHeight()
                                    .widthIn(max = 560.dp)
                                    .fillMaxWidth()
                                    .background(colors.surface),
                            )
                        }
                    }
                    AppScreen.Legal -> {
                        val currentLegal = legalDocument
                        if (currentLegal != null) {
                            LegalDocScreen(
                                document = currentLegal,
                                onBack = { legalDocument = null },
                                modifier = Modifier
                                    .align(Alignment.TopCenter)
                                    .fillMaxHeight()
                                    .widthIn(max = 560.dp)
                                    .fillMaxWidth()
                                    .background(colors.surface),
                            )
                        }
                    }
                    AppScreen.Settings -> SettingsScreen(
                        vm = vm,
                        themeMode = themeMode,
                        onThemeModeChange = onThemeModeChange,
                        appIcon = appIcon,
                        onAppIconChange = onAppIconChange,
                        onBack = { showSettings = false },
                        onOpenSource = { openUrl(SOURCE_URL) },
                        onOpenPrivacy = { legalDocument = LegalDocument.Privacy },
                        onOpenLicense = { legalDocument = LegalDocument.License },
                        onOpenUrl = openUrl,
                        modifier = Modifier
                            .align(Alignment.TopCenter)
                            .fillMaxHeight()
                            .widthIn(max = 560.dp)
                            .fillMaxWidth()
                            .background(colors.surface),
                    )
                    AppScreen.Home -> LazyColumn(
                        state = homeListState,
                        modifier = Modifier
                            .align(Alignment.TopCenter)
                            .fillMaxHeight()
                            .widthIn(max = 560.dp)
                            .fillMaxWidth()
                            .imePadding(),
                        contentPadding = PaddingValues(top = 4.dp, bottom = 24.dp),
                    ) {
                        item(key = "hero") {
                            Box(Modifier.reveal(contentEntered, delayMillis = 0)) {
                                HeroHeader(
                                    entered = contentEntered,
                                    onOpenSettings = { showSettings = true },
                                )
                            }
                        }
                        item(key = "avatar_section") {
                            Column(Modifier.reveal(contentEntered, delayMillis = 70)) {
                                SmallTitle(text = stringResource(R.string.section_avatar))
                                AvatarPickerCard(
                                    enabled = controlsEnabled,
                                    imageBusy = vm.imageBusy,
                                    imageReady = vm.imageReady,
                                    previewImage = vm.previewImage,
                                    launchPicker = launchPicker,
                                )
                            }
                        }
                        if (vm.history.isNotEmpty()) {
                            item(key = "history_section") {
                                Box(
                                    modifier = Modifier
                                        .animateItem()
                                        .reveal(contentEntered, delayMillis = 110),
                                ) {
                                    HistorySection(vm = vm, enabled = controlsEnabled)
                                }
                            }
                        }
                        item(key = "account_section") {
                            Column(Modifier.reveal(contentEntered, delayMillis = 130)) {
                                SmallTitle(text = stringResource(R.string.section_account))
                                AccountCard(
                                    vm = vm,
                                    enabled = controlsEnabled,
                                    passwordVisible = passwordVisible,
                                    onTogglePassword = { passwordVisible = !passwordVisible },
                                    passwordFocus = passwordFocus,
                                )
                            }
                        }
                        item(key = "error") {
                            AnimatedVisibility(
                                visible = vm.errorCode != null,
                                enter = fadeIn() + expandVertically(),
                                exit = fadeOut() + shrinkVertically(),
                            ) {
                                ErrorBanner(vm = vm, code = vm.errorCode)
                            }
                        }
                        item(key = "submit") {
                            Column(Modifier.reveal(contentEntered, delayMillis = 190)) {
                                Spacer(Modifier.height(18.dp))
                                val stageLabel = if (vm.stage in 1..4) {
                                    stringResource(stageLabelRes(vm.stage))
                                } else {
                                    stringResource(R.string.action_submitting)
                                }
                                Button(
                                    onClick = {
                                        keyboardController?.hide()
                                        focusManager.clearFocus()
                                        vm.submit()
                                    },
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .padding(horizontal = 16.dp),
                                    enabled = controlsEnabled,
                                    cornerRadius = 20.dp,
                                    colors = ButtonDefaults.buttonColorsPrimary(),
                                    insideMargin = PaddingValues(horizontal = 20.dp, vertical = 14.dp),
                                ) {
                                    Crossfade(
                                        targetState = vm.busy,
                                        animationSpec = tween(durationMillis = 180),
                                        label = "submitBusy",
                                    ) { busy ->
                                        if (busy) {
                                            Row(verticalAlignment = Alignment.CenterVertically) {
                                                InfiniteProgressIndicator(
                                                    color = colors.onPrimary,
                                                    size = 20.dp,
                                                    strokeWidth = 2.dp,
                                                    orbitingDotSize = 2.dp,
                                                )
                                                Spacer(Modifier.width(10.dp))
                                                Text(
                                                    text = stageLabel,
                                                    style = MiuixTheme.textStyles.button.copy(
                                                        fontWeight = FontWeight.SemiBold,
                                                    ),
                                                )
                                            }
                                        } else {
                                            Text(
                                                text = stringResource(R.string.action_submit),
                                                style = MiuixTheme.textStyles.button.copy(
                                                    fontWeight = FontWeight.SemiBold,
                                                ),
                                            )
                                        }
                                    }
                                }
                                AnimatedVisibility(
                                    visible = vm.busy,
                                    enter = fadeIn(tween(220)) + expandVertically(tween(280)),
                                    exit = fadeOut(tween(150)) + shrinkVertically(tween(240)),
                                ) {
                                    ProgressSteps(
                                        stage = vm.stage,
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .padding(horizontal = 16.dp)
                                            .padding(top = 12.dp),
                                    )
                                }
                            }
                        }
                        item(key = "footer") {
                            Box(Modifier.reveal(contentEntered, delayMillis = 250)) {
                                Footer(onOpenSource = { openUrl(SOURCE_URL) })
                            }
                        }
                    }
                }
            }
        }

        OverlayDialog(
            show = vm.captcha != null,
            title = stringResource(R.string.captcha_title),
            summary = stringResource(R.string.captcha_summary),
            onDismissRequest = { vm.cancelCaptcha() },
        ) {
            vm.captcha?.let { prompt ->
                CaptchaDialogContent(prompt = prompt, vm = vm)
            }
        }

        OverlayDialog(
            show = vm.successVisible,
            title = stringResource(R.string.success_title),
            summary = stringResource(R.string.success_summary),
            onDismissRequest = { vm.dismissSuccess() },
        ) {
            SuccessDialogContent(
                preview = vm.previewImage,
                visible = vm.successVisible,
                onDone = vm::dismissSuccess,
            )
        }

        val availableRelease = (vm.updateStatus as? UpdateStatus.Available)?.release
        OverlayDialog(
            show = vm.showUpdateDialog && availableRelease != null,
            title = stringResource(R.string.update_dialog_title),
            summary = if (availableRelease != null) {
                stringResource(R.string.update_dialog_summary, availableRelease.version)
            } else {
                ""
            },
            onDismissRequest = { vm.dismissUpdateDialog() },
        ) {
            if (availableRelease != null) {
                UpdateDialogContent(
                    vm = vm,
                    release = availableRelease,
                    onOpenUrl = openUrl,
                )
            }
        }

        OverlayDialog(
            show = vm.changelogVisible,
            title = stringResource(R.string.changelog_title),
            summary = stringResource(R.string.changelog_summary, BuildConfig.VERSION_NAME),
            onDismissRequest = { vm.dismissChangelog() },
        ) {
            ChangelogDialogContent(onDone = vm::dismissChangelog)
        }
    }
}

@Composable
private fun ScaffoldContainer(content: @Composable (PaddingValues) -> Unit) {
    val colors = MiuixTheme.colorScheme
    Scaffold(containerColor = colors.surface) { innerPadding ->
        content(innerPadding)
    }
}

@Composable
private fun HeroHeader(entered: Boolean, onOpenSettings: () -> Unit) {
    val colors = MiuixTheme.colorScheme
    val avatarScale by animateFloatAsState(
        targetValue = if (entered) 1f else 0.84f,
        animationSpec = spring(dampingRatio = 0.62f, stiffness = Spring.StiffnessMediumLow),
        label = "heroAvatarScale",
    )
    val avatarRotation by animateFloatAsState(
        targetValue = if (entered) 0f else -8f,
        animationSpec = spring(dampingRatio = 0.62f, stiffness = Spring.StiffnessMediumLow),
        label = "heroAvatarRotation",
    )
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp)
            .padding(top = 8.dp, bottom = 4.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = stringResource(R.string.hero_eyebrow),
                color = colors.primary,
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                letterSpacing = 1.6.sp,
                modifier = Modifier.weight(1f),
            )
            IconButton(onClick = onOpenSettings) {
                Icon(
                    imageVector = MiuixIcons.Settings,
                    contentDescription = stringResource(R.string.action_settings),
                    tint = colors.primary,
                    modifier = Modifier.size(24.dp),
                )
            }
        }
        Spacer(Modifier.height(2.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = stringResource(R.string.hero_title),
                style = MiuixTheme.textStyles.headline1.copy(fontWeight = FontWeight.Bold),
                color = colors.onBackground,
                modifier = Modifier.weight(1f),
            )
            Spacer(Modifier.width(16.dp))
            val avatarShape = RoundedCornerShape(24.dp)
            Image(
                painter = painterResource(R.drawable.app_avatar),
                contentDescription = stringResource(R.string.hero_avatar_description),
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .graphicsLayer {
                        scaleX = avatarScale
                        scaleY = avatarScale
                        rotationZ = avatarRotation
                    }
                    .size(78.dp)
                    .clip(avatarShape)
                    .border(1.dp, colors.outline, avatarShape),
            )
        }
        Spacer(Modifier.height(10.dp))
        Text(
            text = stringResource(R.string.hero_subtitle),
            style = MiuixTheme.textStyles.body2,
            color = colors.onBackgroundVariant,
        )
    }
}

@Composable
private fun AvatarPickerCard(
    enabled: Boolean,
    imageBusy: Boolean,
    imageReady: Boolean,
    previewImage: ImageBitmap?,
    launchPicker: () -> Unit,
) {
    val colors = MiuixTheme.colorScheme
    val previewShape = RoundedCornerShape(26.dp)
    val titleRes = when {
        imageBusy -> R.string.avatar_loading_title
        imageReady -> R.string.avatar_ready_title
        else -> R.string.avatar_empty_title
    }
    val hintRes = when {
        imageBusy -> R.string.avatar_loading_hint
        imageReady -> R.string.avatar_ready_hint
        else -> R.string.avatar_empty_hint
    }
    val previewDescription = stringResource(
        if (imageReady) R.string.avatar_preview_description_ready else R.string.avatar_preview_description_empty,
    )

    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp),
        cornerRadius = 24.dp,
        insideMargin = PaddingValues(16.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(96.dp)
                    .clip(previewShape)
                    .background(colors.secondaryContainer)
                    .clickable(
                        enabled = enabled,
                        role = Role.Button,
                        onClick = launchPicker,
                    )
                    .semantics { contentDescription = previewDescription },
                contentAlignment = Alignment.Center,
            ) {
                val currentPreview = previewImage
                Crossfade(
                    targetState = currentPreview to imageBusy,
                    modifier = Modifier.fillMaxSize(),
                    animationSpec = tween(durationMillis = 240),
                    label = "avatarPreview",
                ) { previewState ->
                    val image = previewState.first
                    val busy = previewState.second
                    Box(
                        modifier = Modifier.fillMaxSize(),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (image != null) {
                            Image(
                                bitmap = image,
                                contentDescription = null,
                                contentScale = ContentScale.Crop,
                                modifier = Modifier.fillMaxSize(),
                            )
                        } else if (busy) {
                            InfiniteProgressIndicator(
                                color = colors.primary,
                                size = 26.dp,
                                strokeWidth = 2.dp,
                                orbitingDotSize = 2.dp,
                            )
                        } else {
                            Icon(
                                imageVector = MiuixIcons.Photos,
                                contentDescription = null,
                                tint = colors.primary,
                                modifier = Modifier.size(30.dp),
                            )
                        }
                    }
                }
                if (currentPreview != null) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.BottomEnd)
                            .padding(6.dp)
                            .size(28.dp)
                            .clip(CircleShape)
                            .background(colors.primary),
                        contentAlignment = Alignment.Center,
                    ) {
                        Crossfade(
                            targetState = imageBusy,
                            animationSpec = tween(durationMillis = 150),
                            label = "previewBusyBadge",
                        ) { busy ->
                            if (busy) {
                                InfiniteProgressIndicator(
                                    color = colors.onPrimary,
                                    size = 14.dp,
                                    strokeWidth = 1.5.dp,
                                    orbitingDotSize = 1.5.dp,
                                )
                            } else {
                                Icon(
                                    imageVector = MiuixIcons.Edit,
                                    contentDescription = null,
                                    tint = colors.onPrimary,
                                    modifier = Modifier.size(14.dp),
                                )
                            }
                        }
                    }
                }
            }
            Spacer(Modifier.width(16.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = stringResource(titleRes),
                    style = MiuixTheme.textStyles.title4.copy(fontWeight = FontWeight.SemiBold),
                    color = colors.onSurfaceContainer,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                Spacer(Modifier.height(4.dp))
                Text(
                    text = stringResource(hintRes),
                    style = MiuixTheme.textStyles.body2,
                    color = colors.onSurfaceContainerVariant,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
                Spacer(Modifier.height(10.dp))
                Button(
                    onClick = launchPicker,
                    enabled = enabled,
                    cornerRadius = 14.dp,
                    minHeight = 38.dp,
                    colors = ButtonDefaults.buttonColors(),
                    insideMargin = PaddingValues(horizontal = 14.dp, vertical = 8.dp),
                ) {
                    if (imageBusy) {
                        InfiniteProgressIndicator(
                            color = colors.onSecondaryVariant,
                            size = 16.dp,
                            strokeWidth = 1.6.dp,
                            orbitingDotSize = 1.6.dp,
                        )
                        Spacer(Modifier.width(8.dp))
                        Text(
                            text = stringResource(R.string.action_submitting),
                            style = MiuixTheme.textStyles.button,
                        )
                    } else {
                        Icon(
                            imageVector = if (imageReady) MiuixIcons.Edit else MiuixIcons.Photos,
                            contentDescription = null,
                            tint = colors.onSecondaryVariant,
                            modifier = Modifier.size(18.dp),
                        )
                        Spacer(Modifier.width(6.dp))
                        Text(
                            text = stringResource(
                                if (imageReady) R.string.action_change_photo else R.string.action_choose_photo,
                            ),
                            style = MiuixTheme.textStyles.button,
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun HistorySection(vm: MainViewModel, enabled: Boolean) {
    val colors = MiuixTheme.colorScheme
    Column(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 24.dp, end = 16.dp, top = 14.dp, bottom = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = stringResource(R.string.section_history),
                    style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.SemiBold),
                    color = colors.onBackgroundVariant,
                )
                Text(
                    text = stringResource(R.string.history_hint),
                    style = MiuixTheme.textStyles.footnote2,
                    color = colors.onBackgroundVariant,
                )
            }
            TextButton(
                text = stringResource(R.string.history_clear),
                onClick = vm::clearHistory,
                enabled = enabled,
                cornerRadius = 12.dp,
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 6.dp),
                textStyle = MiuixTheme.textStyles.footnote1.copy(fontWeight = FontWeight.Medium),
            )
        }
        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            items(vm.history, key = { it.id }) { item ->
                val shape = RoundedCornerShape(18.dp)
                Image(
                    bitmap = item.image,
                    contentDescription = stringResource(R.string.history_item_description),
                    contentScale = ContentScale.Crop,
                    modifier = Modifier
                        .animateItem()
                        .size(68.dp)
                        .clip(shape)
                        .border(1.dp, colors.outline, shape)
                        .pressClickable(
                            enabled = enabled,
                            role = Role.Button,
                            onClick = { vm.useHistoryImage(item.id) },
                        ),
                )
            }
        }
    }
}

@Composable
private fun AccountCard(
    vm: MainViewModel,
    enabled: Boolean,
    passwordVisible: Boolean,
    onTogglePassword: () -> Unit,
    passwordFocus: FocusRequester,
) {
    val colors = MiuixTheme.colorScheme
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp),
        cornerRadius = 24.dp,
        insideMargin = PaddingValues(horizontal = 16.dp, vertical = 14.dp),
    ) {
        if (vm.savedAccounts.isNotEmpty()) {
            Text(
                text = stringResource(R.string.account_saved_title),
                style = MiuixTheme.textStyles.footnote1.copy(fontWeight = FontWeight.Medium),
                color = colors.onSurfaceContainerVariant,
            )
            Spacer(Modifier.height(6.dp))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                vm.savedAccounts.forEach { account ->
                    Row(
                        modifier = Modifier
                            .widthIn(max = 190.dp)
                            .clip(RoundedCornerShape(999.dp))
                            .background(colors.secondaryContainer)
                            .pressClickable(
                                enabled = enabled,
                                role = Role.Button,
                                onClick = { vm.selectSavedAccount(account) },
                            )
                            .padding(horizontal = 12.dp, vertical = 7.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Icon(
                            imageVector = MiuixIcons.Contacts,
                            contentDescription = null,
                            tint = colors.onSecondaryContainer,
                            modifier = Modifier.size(15.dp),
                        )
                        Spacer(Modifier.width(5.dp))
                        Text(
                            text = account,
                            style = MiuixTheme.textStyles.footnote1,
                            color = colors.onSecondaryContainer,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }
                }
            }
            Spacer(Modifier.height(4.dp))
            Text(
                text = stringResource(R.string.account_saved_hint),
                style = MiuixTheme.textStyles.footnote2,
                color = colors.onSurfaceContainerVariant,
            )
            Spacer(Modifier.height(10.dp))
        }
        TextField(
            value = vm.username,
            onValueChange = vm::onUsernameChange,
            modifier = Modifier.fillMaxWidth(),
            label = stringResource(R.string.field_account_label),
            enabled = enabled,
            singleLine = true,
            keyboardOptions = KeyboardOptions(
                keyboardType = KeyboardType.Email,
                imeAction = ImeAction.Next,
            ),
            keyboardActions = KeyboardActions(
                onNext = { passwordFocus.requestFocus() },
            ),
            leadingIcon = {
                Icon(
                    imageVector = MiuixIcons.Contacts,
                    contentDescription = null,
                    tint = colors.onSecondaryContainer,
                    modifier = Modifier.padding(horizontal = 12.dp),
                )
            },
        )
        Spacer(Modifier.height(10.dp))
        TextField(
            value = vm.password,
            onValueChange = vm::onPasswordChange,
            modifier = Modifier
                .fillMaxWidth()
                .focusRequester(passwordFocus),
            label = stringResource(R.string.field_password_label),
            enabled = enabled,
            singleLine = true,
            visualTransformation = if (passwordVisible) {
                VisualTransformation.None
            } else {
                PasswordVisualTransformation()
            },
            keyboardOptions = KeyboardOptions(
                keyboardType = KeyboardType.Password,
                imeAction = ImeAction.Done,
            ),
            keyboardActions = KeyboardActions(
                onDone = {
                    vm.submit()
                },
            ),
            leadingIcon = {
                Icon(
                    imageVector = MiuixIcons.Lock,
                    contentDescription = null,
                    tint = colors.onSecondaryContainer,
                    modifier = Modifier.padding(horizontal = 12.dp),
                )
            },
            trailingIcon = {
                IconButton(
                    onClick = onTogglePassword,
                    enabled = enabled,
                ) {
                    Icon(
                        imageVector = if (passwordVisible) MiuixIcons.Hide else MiuixIcons.Show,
                        contentDescription = stringResource(
                            if (passwordVisible) R.string.password_hide else R.string.password_show,
                        ),
                        tint = colors.onSecondaryContainer,
                        modifier = Modifier.size(22.dp),
                    )
                }
            },
        )
    }
}

@Composable
private fun ErrorBanner(vm: MainViewModel, code: String?) {
    val colors = MiuixTheme.colorScheme
    val context = LocalContext.current
    val codeText = code ?: "unknown"
    val message = stringResource(errorMessageRes(code))
    var copied by remember(codeText) { mutableStateOf(false) }

    LaunchedEffect(copied) {
        if (copied) {
            delay(1800)
            copied = false
        }
    }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp)
            .padding(top = 14.dp)
            .clip(RoundedCornerShape(18.dp))
            .background(colors.errorContainer)
            .padding(horizontal = 14.dp, vertical = 12.dp)
            .semantics { liveRegion = LiveRegionMode.Polite },
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = MiuixIcons.Info,
                contentDescription = null,
                tint = colors.onErrorContainer,
                modifier = Modifier.size(20.dp),
            )
            Spacer(Modifier.width(10.dp))
            Text(
                text = message,
                style = MiuixTheme.textStyles.body2,
                color = colors.onErrorContainer,
                fontWeight = FontWeight.Medium,
                modifier = Modifier.weight(1f),
            )
        }
        Spacer(Modifier.height(6.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = stringResource(R.string.diagnostics_code, codeText),
                style = MiuixTheme.textStyles.footnote2,
                color = colors.onErrorContainer.copy(alpha = 0.85f),
                modifier = Modifier.weight(1f),
            )
            Row(
                modifier = Modifier
                    .clip(RoundedCornerShape(10.dp))
                    .pressClickable(role = Role.Button) {
                        copyToClipboard(context, vm.buildDiagnostics(codeText, message))
                        copied = true
                    }
                    .padding(horizontal = 8.dp, vertical = 5.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Crossfade(
                    targetState = copied,
                    animationSpec = tween(durationMillis = 180),
                    label = "diagnosticsCopied",
                ) { isCopied ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = if (isCopied) MiuixIcons.Ok else MiuixIcons.Copy,
                            contentDescription = null,
                            tint = colors.onErrorContainer,
                            modifier = Modifier.size(14.dp),
                        )
                        Spacer(Modifier.width(4.dp))
                        Text(
                            text = stringResource(
                                if (isCopied) R.string.diagnostics_copied else R.string.diagnostics_copy,
                            ),
                            style = MiuixTheme.textStyles.footnote2.copy(fontWeight = FontWeight.SemiBold),
                            color = colors.onErrorContainer,
                        )
                    }
                }
            }
        }
    }
}

private fun copyToClipboard(context: Context, text: String) {
    val manager = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return
    manager.setPrimaryClip(ClipData.newPlainText("Garana Avatar Changer diagnostics", text))
}

@Composable
private fun ProgressSteps(stage: Int, modifier: Modifier = Modifier) {
    val colors = MiuixTheme.colorScheme
    val steps = listOf(
        MainViewModel.STAGE_LOGIN to R.string.stage_login,
        MainViewModel.STAGE_SIGNING to R.string.stage_signing,
        MainViewModel.STAGE_UPLOADING to R.string.stage_uploading,
        MainViewModel.STAGE_DONE to R.string.stage_done,
    )
    Card(
        modifier = modifier,
        cornerRadius = 20.dp,
        insideMargin = PaddingValues(horizontal = 16.dp, vertical = 10.dp),
    ) {
        Column(modifier = Modifier.fillMaxWidth()) {
            steps.forEach { (step, labelRes) ->
                val completed = stage >= MainViewModel.STAGE_DONE || stage > step
                val current = stage == step
                val active = completed || current
                val indicatorColor by animateColorAsState(
                    targetValue = if (active) colors.primary else colors.secondaryContainer,
                    animationSpec = tween(durationMillis = 260),
                    label = "stepIndicatorColor",
                )
                val indicatorScale by animateFloatAsState(
                    targetValue = if (current && !completed) 1.12f else 1f,
                    animationSpec = spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMediumLow),
                    label = "stepIndicatorScale",
                )
                val labelColor by animateColorAsState(
                    targetValue = if (active) colors.onSurfaceContainer else colors.onSurfaceContainerVariant,
                    animationSpec = tween(durationMillis = 220),
                    label = "stepLabelColor",
                )
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        modifier = Modifier
                            .graphicsLayer {
                                scaleX = indicatorScale
                                scaleY = indicatorScale
                            }
                            .size(22.dp)
                            .clip(CircleShape)
                            .background(indicatorColor),
                        contentAlignment = Alignment.Center,
                    ) {
                        AnimatedContent(
                            targetState = completed,
                            transitionSpec = {
                                (fadeIn(tween(180)) + scaleIn(initialScale = 0.6f)) togetherWith
                                    (fadeOut(tween(120)) + scaleOut(targetScale = 0.6f))
                            },
                            label = "stepCompleted",
                        ) { done ->
                            if (done) {
                                Icon(
                                    imageVector = MiuixIcons.Ok,
                                    contentDescription = null,
                                    tint = colors.onPrimary,
                                    modifier = Modifier.size(14.dp),
                                )
                            } else {
                                Text(
                                    text = step.toString(),
                                    style = MiuixTheme.textStyles.footnote2.copy(fontWeight = FontWeight.Bold),
                                    color = if (current) colors.onPrimary else colors.onSurfaceContainerVariant,
                                )
                            }
                        }
                    }
                    Spacer(Modifier.width(10.dp))
                    Text(
                        text = stringResource(labelRes),
                        style = if (current) {
                            MiuixTheme.textStyles.body2.copy(fontWeight = FontWeight.SemiBold)
                        } else {
                            MiuixTheme.textStyles.body2
                        },
                        color = labelColor,
                        modifier = Modifier.weight(1f),
                    )
                    AnimatedVisibility(
                        visible = current && !completed,
                        enter = fadeIn(tween(200)) + scaleIn(initialScale = 0.7f),
                        exit = fadeOut(tween(140)) + scaleOut(targetScale = 0.7f),
                    ) {
                        InfiniteProgressIndicator(
                            color = colors.primary,
                            size = 14.dp,
                            strokeWidth = 1.5.dp,
                            orbitingDotSize = 1.5.dp,
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun Footer(onOpenSource: () -> Unit) {
    val colors = MiuixTheme.colorScheme
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp)
            .padding(top = 16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = MiuixIcons.Lock,
                contentDescription = null,
                tint = colors.onBackgroundVariant,
                modifier = Modifier.size(13.dp),
            )
            Spacer(Modifier.width(5.dp))
            Text(
                text = stringResource(R.string.privacy_note),
                style = MiuixTheme.textStyles.footnote2,
                color = colors.onBackgroundVariant,
                textAlign = TextAlign.Center,
            )
        }
        Spacer(Modifier.height(4.dp))
        Row(
            modifier = Modifier
                .clip(RoundedCornerShape(12.dp))
                .pressClickable(role = Role.Button, onClick = onOpenSource)
                .padding(horizontal = 12.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = MiuixIcons.Link,
                contentDescription = null,
                tint = colors.primary,
                modifier = Modifier.size(15.dp),
            )
            Spacer(Modifier.width(5.dp))
            Text(
                text = stringResource(R.string.source_link),
                style = MiuixTheme.textStyles.footnote1.copy(fontWeight = FontWeight.Medium),
                color = colors.primary,
            )
        }
        Text(
            text = stringResource(R.string.footer_version),
            style = MiuixTheme.textStyles.footnote2,
            color = colors.onBackgroundVariant.copy(alpha = 0.8f),
            textAlign = TextAlign.Center,
        )
    }
}

@Composable
private fun SettingsScreen(
    vm: MainViewModel,
    themeMode: AppThemeMode,
    onThemeModeChange: (AppThemeMode) -> Unit,
    appIcon: AppIconPreset,
    onAppIconChange: (AppIconPreset) -> Unit,
    onBack: () -> Unit,
    onOpenSource: () -> Unit,
    onOpenPrivacy: () -> Unit,
    onOpenLicense: () -> Unit,
    onOpenUrl: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = MiuixTheme.colorScheme
    val coreVersion = remember { runCatching { Native.version() }.getOrDefault("unknown") }
    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(top = 8.dp, bottom = 24.dp),
    ) {
        item(key = "settings_header") {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp, vertical = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                IconButton(onClick = onBack) {
                    Icon(
                        imageVector = MiuixIcons.ChevronBackward,
                        contentDescription = stringResource(R.string.action_back),
                        tint = colors.onBackground,
                        modifier = Modifier.size(24.dp),
                    )
                }
                Spacer(Modifier.width(4.dp))
                Text(
                    text = stringResource(R.string.settings_title),
                    style = MiuixTheme.textStyles.headline1.copy(fontWeight = FontWeight.Bold),
                    color = colors.onBackground,
                )
            }
        }
        item(key = "settings_theme") {
            SmallTitle(text = stringResource(R.string.settings_section_theme))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                AppThemeMode.entries.forEachIndexed { index, mode ->
                    ThemeOptionRow(
                        mode = mode,
                        selected = themeMode == mode,
                        onClick = { onThemeModeChange(mode) },
                    )
                    if (index < AppThemeMode.entries.lastIndex) {
                        SettingsDivider()
                    }
                }
            }
        }
        item(key = "settings_app_icon") {
            SmallTitle(text = stringResource(R.string.settings_section_icon))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                AppIconPreset.entries.forEachIndexed { index, preset ->
                    AppIconOptionRow(
                        preset = preset,
                        selected = appIcon == preset,
                        onClick = { onAppIconChange(preset) },
                    )
                    if (index < AppIconPreset.entries.lastIndex) {
                        SettingsDivider()
                    }
                }
            }
            Text(
                text = stringResource(R.string.settings_icon_hint),
                style = MiuixTheme.textStyles.footnote1,
                color = colors.onBackgroundVariant,
                modifier = Modifier.padding(horizontal = 24.dp, vertical = 8.dp),
            )
        }
        item(key = "settings_history") {
            SmallTitle(text = stringResource(R.string.settings_section_history))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                SettingsValueRow(
                    label = stringResource(R.string.settings_history_title),
                    value = if (vm.history.isEmpty()) {
                        stringResource(R.string.settings_history_empty)
                    } else {
                        stringResource(R.string.settings_history_count, vm.history.size)
                    },
                )
                SettingsDivider()
                SettingsActionRow(
                    icon = MiuixIcons.Photos,
                    title = stringResource(R.string.settings_clear_history),
                    subtitle = stringResource(R.string.settings_history_hint),
                    enabled = vm.history.isNotEmpty(),
                    onClick = vm::clearHistory,
                )
            }
        }
        item(key = "settings_accounts") {
            SmallTitle(text = stringResource(R.string.settings_section_accounts))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = stringResource(R.string.settings_save_accounts),
                            style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.Medium),
                            color = colors.onSurfaceContainer,
                        )
                        Spacer(Modifier.height(3.dp))
                        Text(
                            text = stringResource(R.string.settings_save_accounts_hint),
                            style = MiuixTheme.textStyles.footnote1,
                            color = colors.onSurfaceContainerVariant,
                        )
                    }
                    Spacer(Modifier.width(12.dp))
                    Switch(
                        checked = vm.saveAccountsEnabled,
                        onCheckedChange = vm::updateSaveAccountsEnabled,
                    )
                }
                SettingsDivider()
                if (vm.savedAccounts.isEmpty()) {
                    SettingsValueRow(
                        label = stringResource(R.string.settings_saved_accounts),
                        value = stringResource(R.string.settings_no_saved_accounts),
                    )
                } else {
                    vm.savedAccounts.forEach { account ->
                        val deleteDescription = stringResource(
                            R.string.settings_delete_account,
                            account,
                        )
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(start = 16.dp, end = 8.dp, top = 4.dp, bottom = 4.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(
                                imageVector = MiuixIcons.Contacts,
                                contentDescription = null,
                                tint = colors.onSurfaceContainerVariant,
                                modifier = Modifier.size(20.dp),
                            )
                            Spacer(Modifier.width(10.dp))
                            Text(
                                text = account,
                                style = MiuixTheme.textStyles.body1,
                                color = colors.onSurfaceContainer,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.weight(1f),
                            )
                            TextButton(
                                text = stringResource(R.string.history_clear),
                                onClick = { vm.removeSavedAccount(account) },
                                cornerRadius = 12.dp,
                                insideMargin = PaddingValues(horizontal = 10.dp, vertical = 6.dp),
                                textStyle = MiuixTheme.textStyles.footnote1.copy(fontWeight = FontWeight.Medium),
                                modifier = Modifier.semantics {
                                    contentDescription = deleteDescription
                                },
                            )
                        }
                    }
                    SettingsDivider()
                    SettingsActionRow(
                        icon = MiuixIcons.Lock,
                        title = stringResource(R.string.settings_clear_accounts),
                        subtitle = null,
                        enabled = true,
                        onClick = vm::clearSavedAccounts,
                    )
                }
            }
        }
        item(key = "settings_updates") {
            SmallTitle(text = stringResource(R.string.settings_section_updates))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                SettingsActionRow(
                    icon = MiuixIcons.Info,
                    title = stringResource(R.string.settings_check_update),
                    subtitle = updateStatusText(vm),
                    enabled = vm.updateStatus !is UpdateStatus.Checking,
                    onClick = { vm.checkForUpdates(manual = true) },
                    showChevron = false,
                    trailing = {
                        val release = (vm.updateStatus as? UpdateStatus.Available)?.release
                        if (release != null) {
                            TextButton(
                                text = stringResource(R.string.update_action_view_release),
                                onClick = {
                                    onOpenUrl(release.apkUrl ?: release.releaseUrl)
                                },
                                cornerRadius = 12.dp,
                                insideMargin = PaddingValues(horizontal = 10.dp, vertical = 6.dp),
                                textStyle = MiuixTheme.textStyles.footnote1.copy(fontWeight = FontWeight.Medium),
                            )
                        }
                    },
                )
                SettingsDivider()
                SettingsActionRow(
                    icon = MiuixIcons.Edit,
                    title = stringResource(R.string.settings_changelog),
                    subtitle = stringResource(R.string.settings_changelog_hint),
                    enabled = true,
                    onClick = vm::openChangelog,
                )
            }
        }
        item(key = "settings_about") {
            SmallTitle(text = stringResource(R.string.settings_section_about))
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 12.dp),
                cornerRadius = 24.dp,
                insideMargin = PaddingValues(vertical = 6.dp),
            ) {
                SettingsValueRow(
                    label = stringResource(R.string.settings_version),
                    value = BuildConfig.VERSION_NAME,
                )
                SettingsDivider()
                SettingsValueRow(
                    label = stringResource(R.string.settings_rust_core),
                    value = coreVersion,
                )
                SettingsDivider()
                SettingsActionRow(
                    icon = MiuixIcons.Lock,
                    title = stringResource(R.string.settings_privacy_policy),
                    subtitle = stringResource(R.string.settings_privacy_policy_hint),
                    enabled = true,
                    onClick = onOpenPrivacy,
                )
                SettingsDivider()
                SettingsActionRow(
                    icon = MiuixIcons.Link,
                    title = stringResource(R.string.settings_license),
                    subtitle = stringResource(R.string.settings_license_hint),
                    enabled = true,
                    onClick = onOpenLicense,
                )
                SettingsDivider()
                SettingsActionRow(
                    icon = MiuixIcons.Link,
                    title = stringResource(R.string.source_link),
                    subtitle = stringResource(R.string.settings_repo_hint),
                    enabled = true,
                    onClick = onOpenSource,
                )
                SettingsDivider()
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 14.dp),
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = MiuixIcons.Lock,
                            contentDescription = null,
                            tint = colors.onSurfaceContainerVariant,
                            modifier = Modifier.size(18.dp),
                        )
                        Spacer(Modifier.width(8.dp))
                        Text(
                            text = stringResource(R.string.settings_privacy_title),
                            style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.Medium),
                            color = colors.onSurfaceContainer,
                        )
                    }
                    Spacer(Modifier.height(6.dp))
                    Text(
                        text = stringResource(R.string.settings_privacy_summary),
                        style = MiuixTheme.textStyles.body2,
                        color = colors.onSurfaceContainerVariant,
                    )
                }
            }
        }
        item(key = "settings_footer") {
            Text(
                text = stringResource(R.string.footer_version),
                style = MiuixTheme.textStyles.footnote2,
                color = colors.onBackgroundVariant.copy(alpha = 0.8f),
                textAlign = TextAlign.Center,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp)
                    .padding(top = 18.dp),
            )
        }
    }
}

@Composable
private fun updateStatusText(vm: MainViewModel): String = when (val status = vm.updateStatus) {
    UpdateStatus.Idle -> stringResource(R.string.update_idle)
    UpdateStatus.Checking -> stringResource(R.string.update_checking)
    is UpdateStatus.UpToDate -> stringResource(R.string.update_up_to_date)
    is UpdateStatus.Available -> stringResource(
        if (vm.isVersionSkipped(status.release.version)) {
            R.string.update_available_skipped
        } else {
            R.string.update_available
        },
        status.release.version,
    )
    UpdateStatus.Failed -> stringResource(R.string.update_failed)
}

@Composable
private fun SettingsActionRow(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    title: String,
    subtitle: String?,
    enabled: Boolean,
    onClick: () -> Unit,
    showChevron: Boolean = true,
    trailing: (@Composable () -> Unit)? = null,
) {
    val colors = MiuixTheme.colorScheme
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .pressClickable(enabled = enabled, role = Role.Button, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = if (enabled) colors.primary else colors.onSurfaceContainerVariant,
            modifier = Modifier.size(22.dp),
        )
        Spacer(Modifier.width(12.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.Medium),
                color = if (enabled) colors.onSurfaceContainer else colors.onSurfaceContainerVariant,
            )
            if (subtitle != null) {
                Spacer(Modifier.height(2.dp))
                Text(
                    text = subtitle,
                    style = MiuixTheme.textStyles.footnote1,
                    color = colors.onSurfaceContainerVariant,
                )
            }
        }
        if (trailing != null) {
            Spacer(Modifier.width(8.dp))
            trailing()
        } else if (showChevron) {
            Spacer(Modifier.width(8.dp))
            Icon(
                imageVector = MiuixIcons.ChevronForward,
                contentDescription = null,
                tint = colors.onSurfaceContainerVariant,
                modifier = Modifier.size(18.dp),
            )
        }
    }
}

@Composable
private fun AppIconOptionRow(
    preset: AppIconPreset,
    selected: Boolean,
    onClick: () -> Unit,
) {
    val colors = MiuixTheme.colorScheme
    val previewScale by animateFloatAsState(
        targetValue = if (selected) 1.06f else 1f,
        animationSpec = spring(dampingRatio = 0.6f, stiffness = Spring.StiffnessMedium),
        label = "appIconPreviewScale",
    )
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .pressClickable(role = Role.RadioButton, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Image(
            painter = painterResource(preset.previewRes),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = Modifier
                .graphicsLayer {
                    scaleX = previewScale
                    scaleY = previewScale
                }
                .size(42.dp)
                .clip(RoundedCornerShape(11.dp)),
        )
        Spacer(Modifier.width(12.dp))
        Text(
            text = stringResource(preset.labelRes),
            style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.Medium),
            color = colors.onSurfaceContainer,
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.width(8.dp))
        RadioButton(selected = selected, onClick = onClick)
    }
}

@Composable
private fun ThemeOptionRow(
    mode: AppThemeMode,
    selected: Boolean,
    onClick: () -> Unit,
) {
    val colors = MiuixTheme.colorScheme
    val iconTint by animateColorAsState(
        targetValue = if (selected) colors.primary else colors.onSurfaceContainerVariant,
        animationSpec = tween(durationMillis = 220),
        label = "themeIconTint",
    )
    val iconScale by animateFloatAsState(
        targetValue = if (selected) 1.08f else 1f,
        animationSpec = spring(dampingRatio = 0.6f, stiffness = Spring.StiffnessMedium),
        label = "themeIconScale",
    )
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .pressClickable(role = Role.RadioButton, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = MiuixIcons.Theme,
            contentDescription = null,
            tint = iconTint,
            modifier = Modifier
                .graphicsLayer {
                    scaleX = iconScale
                    scaleY = iconScale
                }
                .size(22.dp),
        )
        Spacer(Modifier.width(12.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = stringResource(themeLabelRes(mode)),
                style = MiuixTheme.textStyles.body1.copy(fontWeight = FontWeight.Medium),
                color = colors.onSurfaceContainer,
            )
            Spacer(Modifier.height(2.dp))
            Text(
                text = stringResource(themeHintRes(mode)),
                style = MiuixTheme.textStyles.footnote1,
                color = colors.onSurfaceContainerVariant,
            )
        }
        Spacer(Modifier.width(8.dp))
        RadioButton(selected = selected, onClick = onClick)
    }
}

@Composable
private fun SettingsValueRow(label: String, value: String) {
    val colors = MiuixTheme.colorScheme
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = label,
            style = MiuixTheme.textStyles.body1,
            color = colors.onSurfaceContainer,
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.width(12.dp))
        Text(
            text = value,
            style = MiuixTheme.textStyles.body2,
            color = colors.onSurfaceContainerVariant,
        )
    }
}

@Composable
private fun SettingsDivider() {
    val colors = MiuixTheme.colorScheme
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp)
            .height(1.dp)
            .background(colors.dividerLine),
    )
}

@StringRes
private fun themeLabelRes(mode: AppThemeMode): Int = when (mode) {
    AppThemeMode.System -> R.string.settings_theme_system
    AppThemeMode.Light -> R.string.settings_theme_light
    AppThemeMode.Dark -> R.string.settings_theme_dark
}

@StringRes
private fun themeHintRes(mode: AppThemeMode): Int = when (mode) {
    AppThemeMode.System -> R.string.settings_theme_system_hint
    AppThemeMode.Light -> R.string.settings_theme_light_hint
    AppThemeMode.Dark -> R.string.settings_theme_dark_hint
}

@Composable
private fun LegalDocScreen(
    document: LegalDocument,
    onBack: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = MiuixTheme.colorScheme
    val title = stringResource(
        if (document == LegalDocument.Privacy) {
            R.string.privacy_policy_title
        } else {
            R.string.license_title
        },
    )
    val body = if (document == LegalDocument.Privacy) {
        LegalTexts.PRIVACY_POLICY
    } else {
        LegalTexts.LICENSE
    }
    Column(modifier = modifier) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = onBack) {
                Icon(
                    imageVector = MiuixIcons.ChevronBackward,
                    contentDescription = stringResource(R.string.action_back),
                    tint = colors.onBackground,
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.width(4.dp))
            Text(
                text = title,
                style = MiuixTheme.textStyles.headline1.copy(fontWeight = FontWeight.Bold),
                color = colors.onBackground,
            )
        }
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp)
                .padding(bottom = 24.dp),
        ) {
            Text(
                text = body,
                style = MiuixTheme.textStyles.body2,
                color = colors.onBackgroundVariant,
            )
        }
    }
}

@Composable
private fun BoxScope.CropBusyOverlay(visible: Boolean) {
    AnimatedVisibility(
        visible = visible,
        enter = fadeIn(tween(200)),
        exit = fadeOut(tween(150)),
        modifier = Modifier.matchParentSize(),
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(Color.Black.copy(alpha = 0.45f)),
            contentAlignment = Alignment.Center,
        ) {
            InfiniteProgressIndicator(
                color = Color.White,
                size = 30.dp,
                strokeWidth = 2.5.dp,
                orbitingDotSize = 2.5.dp,
            )
        }
    }
}

@Composable
private fun CropScreen(
    vm: MainViewModel,
    session: CropSession,
    modifier: Modifier = Modifier,
) {
    val colors = MiuixTheme.colorScheme
    var zoom by remember(session) { mutableStateOf(1f) }
    var offsetX by remember(session) { mutableStateOf(0f) }
    var offsetY by remember(session) { mutableStateOf(0f) }
    var rotation by remember(session) { mutableStateOf(0) }
    val animatedRotation by animateFloatAsState(
        targetValue = rotation.toFloat(),
        animationSpec = spring(dampingRatio = 0.82f, stiffness = Spring.StiffnessMediumLow),
        label = "cropRotation",
    )

    fun clampOffset(x: Float, y: Float, z: Float, r: Int): Pair<Float, Float> {
        val w = session.bitmap.width.toFloat()
        val h = session.bitmap.height.toFloat()
        if (w <= 0f || h <= 0f) return x to y
        val minDim = minOf(w, h)
        val dispW = w * z / minDim
        val dispH = h * z / minDim
        val rad = Math.toRadians(r.toDouble())
        val c = abs(cos(rad)).toFloat()
        val s = abs(sin(rad)).toFloat()
        val rotW = c * dispW + s * dispH
        val rotH = s * dispW + c * dispH
        val maxX = max(0f, (rotW - 1f) / 2f)
        val maxY = max(0f, (rotH - 1f) / 2f)
        return x.coerceIn(-maxX, maxX) to y.coerceIn(-maxY, maxY)
    }

    Column(
        modifier = modifier
            .verticalScroll(rememberScrollState())
            .padding(bottom = 24.dp),
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = vm::cancelCrop, enabled = !vm.imageBusy) {
                Icon(
                    imageVector = MiuixIcons.ChevronBackward,
                    contentDescription = stringResource(R.string.crop_cancel),
                    tint = colors.onBackground,
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.width(4.dp))
            Text(
                text = stringResource(R.string.crop_title),
                style = MiuixTheme.textStyles.headline1.copy(fontWeight = FontWeight.Bold),
                color = colors.onBackground,
            )
        }
        Text(
            text = stringResource(R.string.crop_hint),
            style = MiuixTheme.textStyles.footnote1,
            color = colors.onBackgroundVariant,
            modifier = Modifier.padding(horizontal = 20.dp),
        )
        Spacer(Modifier.height(14.dp))
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp)
                .aspectRatio(1f)
                .clip(RoundedCornerShape(24.dp))
                .background(Color.Black)
                .border(2.dp, colors.primary, RoundedCornerShape(24.dp))
                .semantics { contentDescription = "Khung cắt ảnh đại diện 512 × 512" }
                .pointerInput(session) {
                    detectTransformGestures { _, pan, gestureZoom, _ ->
                        val newZoom = (zoom * gestureZoom).coerceIn(1f, 5f)
                        val factor = newZoom / zoom
                        val w = session.bitmap.width.toFloat()
                        val h = session.bitmap.height.toFloat()
                        val side = if (size.width > 0) size.width.toFloat() else 1f
                        val rawX = offsetX * factor + pan.x / side
                        val rawY = offsetY * factor + pan.y / side
                        zoom = newZoom
                        val clamped = clampOffset(rawX, rawY, newZoom, rotation)
                        offsetX = clamped.first
                        offsetY = clamped.second
                    }
                },
        ) {
            Canvas(modifier = Modifier.matchParentSize()) {
                val side = size.minDimension
                val w = session.image.width.toFloat()
                val h = session.image.height.toFloat()
                if (side <= 0f || w <= 0f || h <= 0f) return@Canvas
                val fit = max(side / w, side / h)
                val scale = fit * zoom
                withTransform({
                    translate(
                        left = side / 2f + offsetX * side,
                        top = side / 2f + offsetY * side,
                    )
                    rotate(degrees = animatedRotation, pivot = Offset.Zero)
                    scale(scaleX = scale, scaleY = scale, pivot = Offset.Zero)
                    translate(left = -w / 2f, top = -h / 2f)
                }) {
                    drawImage(image = session.image, topLeft = Offset.Zero)
                }
            }
            Canvas(modifier = Modifier.matchParentSize()) {
                val line = Color.White.copy(alpha = 0.55f)
                val third = size.width / 3f
                val stroke = 1.dp.toPx()
                drawLine(line, Offset(third, 0f), Offset(third, size.height), stroke)
                drawLine(line, Offset(third * 2f, 0f), Offset(third * 2f, size.height), stroke)
                drawLine(line, Offset(0f, third), Offset(size.width, third), stroke)
                drawLine(line, Offset(0f, third * 2f), Offset(size.width, third * 2f), stroke)
                drawCircle(
                    color = Color.White.copy(alpha = 0.8f),
                    radius = size.minDimension / 2f - 1.dp.toPx(),
                    center = Offset(size.width / 2f, size.height / 2f),
                    style = androidx.compose.ui.graphics.drawscope.Stroke(width = 1.5.dp.toPx()),
                )
            }
            CropBusyOverlay(visible = vm.imageBusy)
        }
        Spacer(Modifier.height(14.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            TextButton(
                text = stringResource(R.string.crop_rotate),
                onClick = {
                    rotation = (rotation + 90) % 360
                    val clamped = clampOffset(offsetX, offsetY, zoom, rotation)
                    offsetX = clamped.first
                    offsetY = clamped.second
                },
                modifier = Modifier.weight(1f),
                enabled = !vm.imageBusy,
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 10.dp, vertical = 11.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.Medium),
            )
            TextButton(
                text = stringResource(R.string.crop_reset),
                onClick = {
                    zoom = 1f
                    offsetX = 0f
                    offsetY = 0f
                    rotation = 0
                },
                modifier = Modifier.weight(1f),
                enabled = !vm.imageBusy,
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 10.dp, vertical = 11.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.Medium),
            )
        }
        Spacer(Modifier.height(8.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            TextButton(
                text = stringResource(R.string.crop_cancel),
                onClick = vm::cancelCrop,
                modifier = Modifier.weight(1f),
                enabled = !vm.imageBusy,
                cornerRadius = 18.dp,
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 13.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
            )
            Button(
                onClick = {
                    vm.confirmCrop(zoom, offsetX, offsetY, rotation)
                },
                modifier = Modifier.weight(1f),
                enabled = !vm.imageBusy,
                cornerRadius = 18.dp,
                colors = ButtonDefaults.buttonColorsPrimary(),
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 13.dp),
            ) {
                Text(
                    text = stringResource(R.string.crop_confirm),
                    style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
                )
            }
        }
    }
}

@Composable
private fun CaptchaDialogContent(prompt: CaptchaPrompt, vm: MainViewModel) {
    val colors = MiuixTheme.colorScheme
    val focusRequester = remember { FocusRequester() }
    var answer by remember(prompt.handle, prompt.image) { mutableStateOf("") }

    LaunchedEffect(prompt.handle, prompt.image) {
        focusRequester.requestFocus()
    }

    Column(modifier = Modifier.fillMaxWidth()) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(82.dp)
                .clip(RoundedCornerShape(16.dp))
                .background(Color.White),
            contentAlignment = Alignment.Center,
        ) {
            Crossfade(
                targetState = prompt.image,
                modifier = Modifier.fillMaxWidth(),
                animationSpec = tween(durationMillis = 220),
                label = "captchaImage",
            ) { image ->
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(72.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Image(
                        bitmap = image,
                        contentDescription = stringResource(R.string.captcha_image_description),
                        contentScale = ContentScale.Fit,
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(horizontal = 14.dp),
                    )
                }
            }
        }
        Spacer(Modifier.height(14.dp))
        TextField(
            value = answer,
            onValueChange = {
                answer = it
                vm.clearCaptchaInputError()
            },
            modifier = Modifier
                .fillMaxWidth()
                .focusRequester(focusRequester),
            label = stringResource(R.string.captcha_input_label),
            enabled = !vm.captchaBusy,
            singleLine = true,
            keyboardOptions = KeyboardOptions(
                keyboardType = KeyboardType.Ascii,
                imeAction = ImeAction.Done,
            ),
            keyboardActions = KeyboardActions(
                onDone = {
                    if (!vm.captchaBusy) vm.submitCaptcha(answer)
                },
            ),
        )
        val errorCode = prompt.errorCode
        AnimatedContent(
            targetState = errorCode,
            transitionSpec = {
                fadeIn(tween(180)) togetherWith fadeOut(tween(120))
            },
            label = "captchaError",
        ) { code ->
            if (code != null) {
                Column {
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = stringResource(errorMessageRes(code)),
                        color = colors.error,
                        style = MiuixTheme.textStyles.body2,
                        modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite },
                    )
                }
            }
        }
        Spacer(Modifier.height(16.dp))
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            TextButton(
                text = stringResource(R.string.action_cancel),
                onClick = vm::cancelCaptcha,
                modifier = Modifier.weight(1f),
                enabled = !vm.captchaBusy,
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 12.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
            )
            Button(
                onClick = { vm.submitCaptcha(answer) },
                modifier = Modifier.weight(1f),
                enabled = !vm.captchaBusy,
                cornerRadius = 16.dp,
                colors = ButtonDefaults.buttonColorsPrimary(),
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 12.dp),
            ) {
                if (vm.captchaBusy) {
                    InfiniteProgressIndicator(
                        color = colors.onPrimary,
                        size = 18.dp,
                        strokeWidth = 1.8.dp,
                        orbitingDotSize = 1.8.dp,
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = stringResource(R.string.captcha_retrying),
                        style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
                        maxLines = 1,
                    )
                } else {
                    Text(
                        text = stringResource(R.string.action_verify),
                        style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
                    )
                }
            }
        }
    }
}

@Composable
private fun SuccessDialogContent(preview: ImageBitmap?, visible: Boolean, onDone: () -> Unit) {
    val colors = MiuixTheme.colorScheme
    var appeared by remember { mutableStateOf(false) }
    LaunchedEffect(visible) {
        appeared = visible
    }
    val previewScale by animateFloatAsState(
        targetValue = if (appeared) 1f else 0.82f,
        animationSpec = spring(dampingRatio = 0.58f, stiffness = Spring.StiffnessMediumLow),
        label = "successPreviewScale",
    )
    val previewAlpha by animateFloatAsState(
        targetValue = if (appeared) 1f else 0f,
        animationSpec = tween(durationMillis = 220),
        label = "successPreviewAlpha",
    )
    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        if (preview != null) {
            val shape = RoundedCornerShape(32.dp)
            Image(
                bitmap = preview,
                contentDescription = stringResource(R.string.success_preview_description),
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .graphicsLayer {
                        scaleX = previewScale
                        scaleY = previewScale
                        alpha = previewAlpha
                    }
                    .size(112.dp)
                    .clip(shape)
                    .border(2.dp, colors.outline, shape),
            )
            Spacer(Modifier.height(14.dp))
        }
        ProgressSteps(
            stage = MainViewModel.STAGE_DONE,
            modifier = Modifier
                .fillMaxWidth()
                .padding(bottom = 10.dp),
        )
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = MiuixIcons.Lock,
                contentDescription = null,
                tint = colors.onSurfaceContainerVariant,
                modifier = Modifier.size(15.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = stringResource(R.string.success_password_cleared),
                style = MiuixTheme.textStyles.footnote1,
                color = colors.onSurfaceContainerVariant,
                textAlign = TextAlign.Center,
            )
        }
        Spacer(Modifier.height(18.dp))
        Button(
            onClick = onDone,
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 18.dp,
            colors = ButtonDefaults.buttonColorsPrimary(),
            insideMargin = PaddingValues(horizontal = 16.dp, vertical = 13.dp),
        ) {
            Text(
                text = stringResource(R.string.action_done),
                style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
            )
        }
    }
}

@Composable
private fun UpdateDialogContent(
    vm: MainViewModel,
    release: ReleaseInfo,
    onOpenUrl: (String) -> Unit,
) {
    val colors = MiuixTheme.colorScheme
    Column(modifier = Modifier.fillMaxWidth()) {
        if (release.notes.isNotBlank()) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(max = 200.dp)
                    .verticalScroll(rememberScrollState()),
            ) {
                Text(
                    text = release.notes,
                    style = MiuixTheme.textStyles.body2,
                    color = colors.onSurfaceContainerVariant,
                )
            }
            Spacer(Modifier.height(14.dp))
        } else {
            Text(
                text = stringResource(R.string.update_no_notes),
                style = MiuixTheme.textStyles.body2,
                color = colors.onSurfaceContainerVariant,
            )
            Spacer(Modifier.height(14.dp))
        }
        Button(
            onClick = {
                onOpenUrl(release.apkUrl ?: release.releaseUrl)
                vm.dismissUpdateDialog()
            },
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 18.dp,
            colors = ButtonDefaults.buttonColorsPrimary(),
            insideMargin = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
        ) {
            Text(
                text = stringResource(
                    if (release.apkUrl != null) {
                        R.string.update_action_download_apk
                    } else {
                        R.string.update_action_view_release
                    },
                ),
                style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
            )
        }
        if (release.apkUrl != null && release.releaseUrl.isNotBlank()) {
            Spacer(Modifier.height(4.dp))
            TextButton(
                text = stringResource(R.string.update_action_view_release),
                onClick = {
                    onOpenUrl(release.releaseUrl)
                    vm.dismissUpdateDialog()
                },
                modifier = Modifier.fillMaxWidth(),
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 12.dp, vertical = 10.dp),
                textStyle = MiuixTheme.textStyles.button,
            )
        }
        Spacer(Modifier.height(8.dp))
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            TextButton(
                text = stringResource(R.string.update_action_later),
                onClick = vm::dismissUpdateDialog,
                modifier = Modifier.weight(1f),
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 8.dp, vertical = 11.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.Medium),
            )
            TextButton(
                text = stringResource(R.string.update_action_skip),
                onClick = vm::skipAvailableVersion,
                modifier = Modifier.weight(1f),
                cornerRadius = 16.dp,
                insideMargin = PaddingValues(horizontal = 8.dp, vertical = 11.dp),
                textStyle = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.Medium),
            )
        }
    }
}

@Composable
private fun ChangelogDialogContent(onDone: () -> Unit) {
    val colors = MiuixTheme.colorScheme
    Column(modifier = Modifier.fillMaxWidth()) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(max = 360.dp)
                .verticalScroll(rememberScrollState()),
        ) {
            Text(
                text = LegalTexts.CHANGELOG,
                style = MiuixTheme.textStyles.body2,
                color = colors.onSurfaceContainerVariant,
            )
        }
        Spacer(Modifier.height(16.dp))
        Button(
            onClick = onDone,
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 18.dp,
            colors = ButtonDefaults.buttonColorsPrimary(),
            insideMargin = PaddingValues(horizontal = 16.dp, vertical = 13.dp),
        ) {
            Text(
                text = stringResource(R.string.action_done),
                style = MiuixTheme.textStyles.button.copy(fontWeight = FontWeight.SemiBold),
            )
        }
    }
}

@StringRes
private fun stageLabelRes(stage: Int): Int = when (stage) {
    MainViewModel.STAGE_LOGIN -> R.string.stage_login
    MainViewModel.STAGE_SIGNING -> R.string.stage_signing
    MainViewModel.STAGE_UPLOADING -> R.string.stage_uploading
    MainViewModel.STAGE_DONE -> R.string.stage_done
    else -> R.string.action_submitting
}

@StringRes
internal fun errorMessageRes(code: String?): Int = when (code) {
    "missing_username" -> R.string.err_missing_username
    "missing_password" -> R.string.err_missing_password
    "missing_image" -> R.string.err_missing_image
    "image_loading" -> R.string.err_image_loading
    "image_unreadable" -> R.string.err_image_unreadable
    "image_picker_unavailable" -> R.string.err_image_picker_unavailable
    "image_busy" -> R.string.err_image_busy
    "image_too_large" -> R.string.err_image_too_large
    "unsupported_format" -> R.string.err_unsupported_format
    "captcha_empty" -> R.string.err_captcha_empty
    "captcha_wrong" -> R.string.err_captcha_wrong
    "captcha_fetch_failed" -> R.string.err_captcha_fetch
    "captcha_required" -> R.string.err_captcha_required
    "login_rejected" -> R.string.err_login_rejected
    "network_error" -> R.string.err_network
    "server_error" -> R.string.err_server
    "http_error" -> R.string.err_http
    "invalid_image" -> R.string.err_invalid_image
    "invalid_state" -> R.string.err_invalid_state
    "integrity_error" -> R.string.err_integrity
    "invalid_argument" -> R.string.err_invalid_argument
    "not_logged_in" -> R.string.err_not_logged_in
    "internal_error" -> R.string.err_internal
    else -> R.string.err_generic
}
