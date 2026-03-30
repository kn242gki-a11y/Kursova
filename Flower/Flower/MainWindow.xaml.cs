using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;
using Microsoft.Win32;

namespace FlowerShopApp
{
    public partial class MainWindow : Window
    {
        string connectionString = "Server=.;Database=InternetFlowerShop;Trusted_Connection=True;TrustServerCertificate=True;";
        byte[] selectedImageData = null; // Тимчасове сховище для фото

        public MainWindow()
        {
            InitializeComponent();
            Refresh_Click(null, null);
        }

        // Завантаження даних у таблицю
        private void LoadData(string query)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    dataGridMain.ItemsSource = dt.DefaultView;
                }
            }
            catch (Exception ex) { MessageBox.Show("Помилка завантаження: " + ex.Message); }
        }

        private void Refresh_Click(object sender, RoutedEventArgs e) =>
            LoadData("SELECT id_flower, name, price, stock, image_data FROM Flower");

        // --- РОБОТА З ФОТО ---

        private void UploadPhoto_Click(object sender, RoutedEventArgs e)
        {
            OpenFileDialog dlg = new OpenFileDialog();
            dlg.Filter = "Зображення|*.jpg;*.png;*.jpeg;*.bmp";
            if (dlg.ShowDialog() == true)
            {
                selectedImageData = File.ReadAllBytes(dlg.FileName);
                ShowImage(selectedImageData);
            }
        }

        private void ClearPhoto_Click(object sender, RoutedEventArgs e)
        {
            selectedImageData = null;
            imgFlower.Source = null;
        }

        private void ShowImage(byte[] data)
        {
            if (data == null || data.Length == 0) { imgFlower.Source = null; return; }
            var bitmap = new BitmapImage();
            using (var ms = new MemoryStream(data))
            {
                bitmap.BeginInit();
                bitmap.StreamSource = ms;
                bitmap.CacheOption = BitmapCacheOption.OnLoad;
                bitmap.EndInit();
            }
            imgFlower.Source = bitmap;
        }

        // --- ОПЕРАЦІЇ З ДАНИМИ ---

        private void Add_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = "INSERT INTO Flower (name, price, stock, id_category, image_data) VALUES (@name, @price, @stock, 1, @img)";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@name", newNameBox.Text);
                    cmd.Parameters.AddWithValue("@price", newPriceBox.Text);
                    cmd.Parameters.AddWithValue("@stock", newStockBox.Text);
                    cmd.Parameters.Add("@img", SqlDbType.VarBinary).Value = (object)selectedImageData ?? DBNull.Value;

                    cmd.ExecuteNonQuery();
                }
                Refresh_Click(null, null);
                MessageBox.Show("Нову квітку додано!");
            }
            catch (Exception ex) { MessageBox.Show("Помилка додавання: " + ex.Message); }
        }

        private void Edit_Click(object sender, RoutedEventArgs e)
        {
            if (dataGridMain.SelectedItem is DataRowView row)
            {
                try
                {
                    int id = Convert.ToInt32(row["id_flower"]);
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();
                        string query = "UPDATE Flower SET name=@name, price=@price, stock=@stock, image_data=@img WHERE id_flower=@id";
                        SqlCommand cmd = new SqlCommand(query, conn);
                        cmd.Parameters.AddWithValue("@name", newNameBox.Text);
                        cmd.Parameters.AddWithValue("@price", newPriceBox.Text);
                        cmd.Parameters.AddWithValue("@stock", newStockBox.Text);
                        cmd.Parameters.AddWithValue("@id", id);
                        cmd.Parameters.Add("@img", SqlDbType.VarBinary).Value = (object)selectedImageData ?? DBNull.Value;

                        cmd.ExecuteNonQuery();
                    }
                    Refresh_Click(null, null);
                    MessageBox.Show("Дані оновлено!");
                }
                catch (Exception ex) { MessageBox.Show("Помилка редагування: " + ex.Message); }
            }
        }

        private void Delete_Click(object sender, RoutedEventArgs e)
        {
            if (dataGridMain.SelectedItem is DataRowView row)
            {
                if (MessageBox.Show("Видалити цей запис?", "Підтвердження", MessageBoxButton.YesNo) == MessageBoxResult.Yes)
                {
                    int id = Convert.ToInt32(row["id_flower"]);
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();
                        new SqlCommand($"DELETE FROM Flower WHERE id_flower={id}", conn).ExecuteNonQuery();
                    }
                    Refresh_Click(null, null);
                }
            }
        }

        private void DataGridMain_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (dataGridMain.SelectedItem is DataRowView row)
            {
                newNameBox.Text = row["name"].ToString();
                newStockBox.Text = row["stock"].ToString();
                newPriceBox.Text = row["price"].ToString();

                if (row["image_data"] != DBNull.Value)
                {
                    selectedImageData = (byte[])row["image_data"];
                    ShowImage(selectedImageData);
                }
                else { ClearPhoto_Click(null, null); }
            }
        }

        // Інші кнопки
        private void Search_Click(object sender, RoutedEventArgs e) =>
            LoadData($"SELECT * FROM Flower WHERE name LIKE N'%{txtSearch.Text}%'");

        private void Report_Click(object sender, RoutedEventArgs e) => LoadData("EXEC GetFlowerStats");

        private void Orders_Click(object sender, RoutedEventArgs e) => LoadData("SELECT * FROM [Order]");

        private void Reviews_Click(object sender, RoutedEventArgs e) =>
            LoadData("SELECT f.name, r.review_text, r.score FROM Flower f JOIN Review r ON f.id_flower = r.id_flower");
    }
}