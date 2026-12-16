using System.Globalization;
using System.IO;
using System.Windows.Data;
using System.Windows.Media.Imaging;

namespace Pr4_Gordov.WPF.Services;

public class ProductImageConverter : IValueConverter
{
    public object? Convert(object value, Type targetType, object parameter, CultureInfo culture)
    {
        string? fileName = value as string;
        string imagesDir = Path.Combine(AppContext.BaseDirectory, "Images");

        string targetPath = !string.IsNullOrWhiteSpace(fileName)
            ? Path.Combine(imagesDir, Path.GetFileName(fileName))
            : Path.Combine(imagesDir, "placeholder.png");

        if (!File.Exists(targetPath))
        {
            targetPath = Path.Combine(imagesDir, "placeholder.png");
        }

        if (!File.Exists(targetPath))
        {
            return null;
        }

        try
        {
            var bmp = new BitmapImage();
            bmp.BeginInit();
            bmp.CacheOption = BitmapCacheOption.OnLoad;
            bmp.UriSource = new Uri(targetPath, UriKind.Absolute);
            bmp.EndInit();
            bmp.Freeze();
            return bmp;
        }
        catch
        {
            return null;
        }
    }

    public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
    {
        throw new NotSupportedException();
    }
}
