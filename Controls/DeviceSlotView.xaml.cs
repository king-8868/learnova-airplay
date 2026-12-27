using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using TouShangLaiAirPlay.Video;

namespace TouShangLaiAirPlay.Controls
{
    public partial class DeviceSlotView : UserControl
    {
        private MediaFoundationH264Decoder? _decoder;
        private WriteableBitmap? _bitmap;
        private readonly object _decoderLock = new();
        private int _slotIndex;
        private bool _isConnected;
        private bool _isMaximized;
        private bool _isFullscreen;
        private bool _stretchFill;
        private bool _isMuted;
        private int _rotationAngle;
        private string _deviceName = string.Empty;

        private int _fpsFrameCount;
        private readonly Stopwatch _fpsWatch = Stopwatch.StartNew();
        private double _currentFps;

        public event EventHandler<int>? MaximizeRequested;
        public event EventHandler<int>? DisconnectRequested;
        public event EventHandler<(int SlotIndex, bool Muted)>? MuteToggled;
        public event EventHandler? StretchToggleRequested;
        public event EventHandler? FullscreenToggleRequested;

        public int SlotIndex
        {
            get => _slotIndex;
            set
            {
                _slotIndex = value;
                IdleSlotNumberText.Text = (value + 1).ToString();
                RefreshLocalization();
            }
        }

        public bool IsConnected => _isConnected;

        public DeviceSlotView()
        {
            InitializeComponent();
        }

        public void RefreshLocalization()
        {
            SlotLabelText.Text = L.T("DeviceN", _slotIndex + 1);
            IdleHintText.Text = L.T("IdleHint");
            if (!_isConnected)
            {
                IdleTitleText.Text = L.T("WaitingDevice", _slotIndex + 1);
                DeviceNameText.Text = L.T("NotConnected");
            }
            MuteBtn.ToolTip = _isMuted ? L.T("MutedTip") : L.T("MuteTip");
            RotateBtn.Content = _rotationAngle == 0 ? L.T("Rotate") : $"⟳ {_rotationAngle}°";
            RotateBtn.ToolTip = L.T("RotateTip");
            MaximizeBtn.Content = _isMaximized ? L.T("BackQuad") : L.T("Maximize");
            MaximizeBtn.ToolTip = _isMaximized ? L.T("BackQuadTip") : L.T("MaximizeTip");
            DisconnectBtn.ToolTip = L.T("DisconnectTip");
        }

        public void RefreshTheme()
        {
            if (!_isFullscreen)
            {
                RootBorder.SetResourceReference(Border.BorderBrushProperty, _isConnected ? "AccentBrush" : "BorderSoft");
                if (_isConnected && VideoImage.Visibility == Visibility.Visible)
                {
                    RootBorder.Background = new SolidColorBrush(Color.FromRgb(18, 22, 32));
                }
                else
                {
                    RootBorder.SetResourceReference(Border.BackgroundProperty, "BgCard");
                }
            }
        }

        public void SetStretchFill(bool stretchFill)
        {
            _stretchFill = stretchFill;
            VideoImage.Stretch = stretchFill ? Stretch.Fill : Stretch.Uniform;
            VideoImage.HorizontalAlignment = stretchFill ? HorizontalAlignment.Stretch : HorizontalAlignment.Center;
            VideoImage.VerticalAlignment = stretchFill ? VerticalAlignment.Stretch : VerticalAlignment.Center;
        }

        public void SetFullscreenMode(bool isFullscreen)
        {
            _isFullscreen = isFullscreen;
            TopOverlay.Visibility = isFullscreen ? Visibility.Collapsed : Visibility.Visible;
            RootBorder.CornerRadius = isFullscreen ? new CornerRadius(0) : new CornerRadius(14);
            RootBorder.BorderThickness = isFullscreen ? new Thickness(0) : new Thickness(1.8);
            if (isFullscreen)
            {
                RootBorder.Background = Brushes.Black;
                Background = Brushes.Black;
            }
            else
            {
                Background = Brushes.Transparent;
                RefreshTheme();
            }
        }

        public void SetMaximizedState(bool isMaximized)
        {
            _isMaximized = isMaximized;
            MaximizeBtn.Content = isMaximized ? L.T("BackQuad") : L.T("Maximize");
            MaximizeBtn.ToolTip = isMaximized ? L.T("BackQuadTip") : L.T("MaximizeTip");
        }

        public void SetConnected(string deviceName, string clientIp)
        {
            Dispatcher.BeginInvoke(() =>
            {
                _isConnected = true;
                _deviceName = string.IsNullOrWhiteSpace(deviceName) ? clientIp : deviceName;
                StatusDot.Fill = new SolidColorBrush(Color.FromRgb(34, 197, 94));
                if (!_isFullscreen)
                {
                    RootBorder.SetResourceReference(Border.BorderBrushProperty, "AccentBrush");
                }
                DeviceNameText.Text = _deviceName;
                StatsText.Text = L.T("Connecting");
                DisconnectBtn.Visibility = Visibility.Visible;
                IdleTitleText.Text = L.T("ConnectedWaiting", _deviceName);

                ApplyRotation(AppSettings.Current.GetRotation(_deviceName), save: false);
            });
        }

        public void SetStatus(string status)
        {
            Dispatcher.BeginInvoke(() =>
            {
                if (!_isConnected) return;
                if (VideoImage.Visibility != Visibility.Visible)
                {
                    StatsText.Text = status;
                    IdleTitleText.Text = $"{_deviceName}：{status}";
                }
            });
        }

        public void SetDisconnected()
        {
            lock (_decoderLock)
            {
                _decoder?.Dispose();
                _decoder = null;
            }

            Dispatcher.BeginInvoke(() =>
            {
                _isConnected = false;
                _deviceName = string.Empty;
                _bitmap = null;
                VideoImage.Source = null;
                VideoImage.Visibility = Visibility.Collapsed;
                IdlePanel.Visibility = Visibility.Visible;
                IdleTitleText.Text = L.T("WaitingDevice", _slotIndex + 1);
                StatusDot.Fill = new SolidColorBrush(Color.FromRgb(148, 163, 184));
                if (!_isFullscreen)
                {
                    RefreshTheme();
                }
                DeviceNameText.Text = L.T("NotConnected");
                StatsText.Text = string.Empty;
                DisconnectBtn.Visibility = Visibility.Collapsed;
                ApplyRotation(0, save: false);
            });
        }

        public void ApplyRotation(int degrees, bool save = true)
        {
            _rotationAngle = ((degrees % 360) + 360) % 360;
            VideoRotate.Angle = _rotationAngle;
            RotateBtn.Content = _rotationAngle == 0 ? L.T("Rotate") : $"⟳ {_rotationAngle}°";
            if (save && _isConnected && !string.IsNullOrWhiteSpace(_deviceName))
            {
                AppSettings.Current.SetRotation(_deviceName, _rotationAngle);
            }
        }

        public void PushH264Frame(byte[] annexBData, bool spsPpsChanged, int width = 0, int height = 0)
        {
            DecodedVideoFrame? decoded;
            lock (_decoderLock)
            {
                if (_decoder == null || spsPpsChanged)
                {
                    try { _decoder?.Dispose(); } catch { }
                    _decoder = new MediaFoundationH264Decoder(
                        width > 16 ? width : 1920,
                        height > 16 ? height : 1080);
                }

                try
                {
                    decoded = _decoder.Decode(annexBData);
                }
                catch
                {
                    try { _decoder.Dispose(); } catch { }
                    _decoder = new MediaFoundationH264Decoder(
                        width > 16 ? width : 1920,
                        height > 16 ? height : 1080);
                    try { decoded = _decoder.Decode(annexBData); }
                    catch { decoded = null; }
                }
            }

            if (decoded == null) return;

            _fpsFrameCount++;
            if (_fpsWatch.ElapsedMilliseconds >= 1000)
            {
                _currentFps = _fpsFrameCount * 1000.0 / _fpsWatch.ElapsedMilliseconds;
                _fpsFrameCount = 0;
                _fpsWatch.Restart();
            }

            double fpsSnapshot = _currentFps;
            Dispatcher.BeginInvoke(() => RenderDecodedFrame(decoded, fpsSnapshot));
        }

        private void RenderDecodedFrame(DecodedVideoFrame frame, double fps)
        {
            if (!_isConnected) return;

            if (_bitmap == null || _bitmap.PixelWidth != frame.Width || _bitmap.PixelHeight != frame.Height)
            {
                _bitmap = new WriteableBitmap(frame.Width, frame.Height, 96, 96, PixelFormats.Bgra32, null);
                VideoImage.Source = _bitmap;
            }

            _bitmap.WritePixels(
                new Int32Rect(0, 0, frame.Width, frame.Height),
                frame.BgraPixels,
                frame.Stride,
                0);

            if (VideoImage.Visibility != Visibility.Visible)
            {
                VideoImage.Visibility = Visibility.Visible;
                IdlePanel.Visibility = Visibility.Collapsed;
                if (!_isFullscreen)
                {
                    RootBorder.Background = new SolidColorBrush(Color.FromRgb(18, 22, 32));
                }
            }

            StatsText.Text = fps > 0
                ? $"{frame.Width}×{frame.Height} · {fps:F0} FPS"
                : $"{frame.Width}×{frame.Height}";
        }

        private void MuteBtn_Click(object sender, RoutedEventArgs e)
        {
            _isMuted = !_isMuted;
            MuteBtn.Content = _isMuted ? "🔇" : "🔊";
            MuteBtn.ToolTip = _isMuted ? L.T("MutedTip") : L.T("MuteTip");
            MuteToggled?.Invoke(this, (_slotIndex, _isMuted));
        }

        private void RotateBtn_Click(object sender, RoutedEventArgs e) => ApplyRotation(_rotationAngle + 90, save: true);
        private void MenuRotateReset_Click(object sender, RoutedEventArgs e) => ApplyRotation(0, save: true);
        private void MaximizeBtn_Click(object sender, RoutedEventArgs e) => MaximizeRequested?.Invoke(this, _slotIndex);
        private void DisconnectBtn_Click(object sender, RoutedEventArgs e) => DisconnectRequested?.Invoke(this, _slotIndex);
        private void MenuStretch_Click(object sender, RoutedEventArgs e) => StretchToggleRequested?.Invoke(this, EventArgs.Empty);
        private void MenuFullscreen_Click(object sender, RoutedEventArgs e) => FullscreenToggleRequested?.Invoke(this, EventArgs.Empty);

        private void SlotMenu_Opened(object sender, RoutedEventArgs e)
        {
            MenuMaximize.Header = _isMaximized ? L.T("MenuBackQuad") : L.T("MenuMaximize");
            MenuRotate.Header = _rotationAngle == 0 ? L.T("MenuRotate") : L.T("MenuRotateCur", _rotationAngle);
            MenuRotateReset.Header = L.T("MenuRotateReset");
            MenuRotateReset.IsEnabled = _rotationAngle != 0;
            MenuStretch.Header = L.T("MenuStretch");
            MenuStretch.IsChecked = _stretchFill;
            MenuMute.Header = L.T("MenuMute");
            MenuMute.IsChecked = _isMuted;
            MenuFullscreen.Header = _isFullscreen ? L.T("MenuExitFullscreen") : L.T("MenuFullscreen");
            MenuDisconnect.Header = L.T("MenuDisconnect");
            MenuDisconnect.IsEnabled = _isConnected;
        }

        private void RootBorder_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2)
            {
                MaximizeRequested?.Invoke(this, _slotIndex);
            }
        }

        public void DisposeDecoder()
        {
            lock (_decoderLock)
            {
                _decoder?.Dispose();
                _decoder = null;
            }
        }
    }
}
