-- Skema basis data Sistem Consignment Shoes (MySQL/MariaDB)

CREATE TABLE KodePos (
  kodePos CHAR(5) NOT NULL,
  kota VARCHAR(50) NOT NULL,
  PRIMARY KEY (kodePos)
);

CREATE TABLE Admin (
  adminNo INT NOT NULL AUTO_INCREMENT,
  namaAdmin VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  noHP VARCHAR(15) NOT NULL,
  PRIMARY KEY (adminNo),
  UNIQUE (email)
);

CREATE TABLE Consigner (
  consignerNo INT NOT NULL AUTO_INCREMENT,
  namaConsigner VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  noHP VARCHAR(15) NOT NULL,
  jalan VARCHAR(150) NOT NULL,
  kodePos CHAR(5) NOT NULL,
  namaBank VARCHAR(50) NOT NULL,
  noRekening VARCHAR(25) NOT NULL,
  tanggalDaftar DATE NOT NULL,
  PRIMARY KEY (consignerNo),
  UNIQUE (email),
  FOREIGN KEY (kodePos) REFERENCES KodePos(kodePos) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Buyer (
  buyerNo INT NOT NULL AUTO_INCREMENT,
  namaBuyer VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  noHP VARCHAR(15) NOT NULL,
  jalan VARCHAR(150) NOT NULL,
  kodePos CHAR(5) NOT NULL,
  PRIMARY KEY (buyerNo),
  UNIQUE (email),
  FOREIGN KEY (kodePos) REFERENCES KodePos(kodePos) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Produk (
  produkNo INT NOT NULL AUTO_INCREMENT,
  consignerNo INT NOT NULL,
  adminNo INT NULL,
  namaProduk VARCHAR(100) NOT NULL,
  merek VARCHAR(50) NOT NULL,
  ukuran VARCHAR(10) NOT NULL,
  kondisi VARCHAR(20) NOT NULL,
  deskripsi TEXT NULL,
  hargaEstimasi DECIMAL(12,2) NOT NULL,
  hargaJual DECIMAL(12,2) NULL,
  persenKomisi DECIMAL(5,2) NULL,
  statusVerifikasi VARCHAR(15) NOT NULL DEFAULT 'Menunggu',
  catatanVerifikasi VARCHAR(255) NULL,
  statusProduk VARCHAR(15) NOT NULL DEFAULT 'Belum Tayang',
  tanggalPengajuan DATE NOT NULL,
  tanggalVerifikasi DATE NULL,
  PRIMARY KEY (produkNo),
  CHECK (kondisi IN ('Baru', 'Seperti Baru', 'Bekas Baik', 'Bekas Layak')),
  CHECK (statusVerifikasi IN ('Menunggu', 'Disetujui', 'Ditolak')),
  CHECK (statusProduk IN ('Belum Tayang', 'Tersedia', 'Dipesan', 'Terjual', 'Ditarik')),
  CHECK (hargaEstimasi > 0),
  CHECK (hargaJual IS NULL OR hargaJual > 0),
  CHECK (persenKomisi IS NULL OR (persenKomisi > 0 AND persenKomisi <= 100)),
  FOREIGN KEY (consignerNo) REFERENCES Consigner(consignerNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (adminNo) REFERENCES Admin(adminNo) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE FotoProduk (
  fotoNo INT NOT NULL AUTO_INCREMENT,
  produkNo INT NOT NULL,
  urlFoto VARCHAR(255) NOT NULL,
  PRIMARY KEY (fotoNo),
  UNIQUE (urlFoto),
  FOREIGN KEY (produkNo) REFERENCES Produk(produkNo) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Keranjang (
  keranjangNo INT NOT NULL AUTO_INCREMENT,
  buyerNo INT NOT NULL,
  produkNo INT NOT NULL,
  tanggalDitambah DATETIME NOT NULL,
  PRIMARY KEY (keranjangNo),
  UNIQUE (buyerNo, produkNo),
  FOREIGN KEY (buyerNo) REFERENCES Buyer(buyerNo) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (produkNo) REFERENCES Produk(produkNo) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Pesanan (
  pesananNo INT NOT NULL AUTO_INCREMENT,
  buyerNo INT NOT NULL,
  tanggalPesanan DATETIME NOT NULL,
  jalanKirim VARCHAR(150) NOT NULL,
  kodePosKirim CHAR(5) NOT NULL,
  statusPesanan VARCHAR(20) NOT NULL DEFAULT 'Menunggu Pembayaran',
  kurir VARCHAR(30) NULL,
  noResi VARCHAR(40) NULL,
  tanggalKirim DATE NULL,
  PRIMARY KEY (pesananNo),
  CHECK (statusPesanan IN ('Menunggu Pembayaran', 'Dibayar', 'Diproses', 'Dikirim', 'Selesai', 'Dibatalkan', 'Retur')),
  FOREIGN KEY (buyerNo) REFERENCES Buyer(buyerNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (kodePosKirim) REFERENCES KodePos(kodePos) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Pencairan (
  pencairanNo INT NOT NULL AUTO_INCREMENT,
  consignerNo INT NOT NULL,
  adminNo INT NOT NULL,
  tanggalPencairan DATETIME NOT NULL,
  buktiTransfer VARCHAR(255) NOT NULL,
  PRIMARY KEY (pencairanNo),
  FOREIGN KEY (consignerNo) REFERENCES Consigner(consignerNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (adminNo) REFERENCES Admin(adminNo) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE DetailPesanan (
  detailNo INT NOT NULL AUTO_INCREMENT,
  pesananNo INT NOT NULL,
  produkNo INT NOT NULL,
  pencairanNo INT NULL,
  PRIMARY KEY (detailNo),
  UNIQUE (pesananNo, produkNo),
  FOREIGN KEY (pesananNo) REFERENCES Pesanan(pesananNo) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (produkNo) REFERENCES Produk(produkNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (pencairanNo) REFERENCES Pencairan(pencairanNo) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Pembayaran (
  pembayaranNo INT NOT NULL AUTO_INCREMENT,
  pesananNo INT NOT NULL,
  adminNo INT NULL,
  metodePembayaran VARCHAR(20) NOT NULL,
  jumlahBayar DECIMAL(12,2) NOT NULL,
  buktiPembayaran VARCHAR(255) NOT NULL,
  tanggalBayar DATETIME NOT NULL,
  statusPembayaran VARCHAR(20) NOT NULL DEFAULT 'Menunggu Verifikasi',
  catatanVerifikasi VARCHAR(255) NULL,
  tanggalVerifikasi DATETIME NULL,
  PRIMARY KEY (pembayaranNo),
  CHECK (metodePembayaran IN ('Transfer', 'Virtual Account', 'E-Wallet', 'QRIS')),
  CHECK (statusPembayaran IN ('Menunggu Verifikasi', 'Valid', 'Ditolak')),
  CHECK (jumlahBayar > 0),
  FOREIGN KEY (pesananNo) REFERENCES Pesanan(pesananNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (adminNo) REFERENCES Admin(adminNo) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE ReturComplain (
  returNo INT NOT NULL AUTO_INCREMENT,
  detailNo INT NOT NULL,
  adminNo INT NULL,
  jenis VARCHAR(10) NOT NULL,
  alasan VARCHAR(500) NOT NULL,
  buktiFoto VARCHAR(255) NULL,
  bankRefund VARCHAR(50) NOT NULL,
  noRekeningRefund VARCHAR(25) NOT NULL,
  namaRekeningRefund VARCHAR(100) NOT NULL,
  tanggalPengajuan DATETIME NOT NULL,
  statusRetur VARCHAR(20) NOT NULL DEFAULT 'Diajukan',
  catatanPenanganan VARCHAR(255) NULL,
  tanggalPenanganan DATETIME NULL,
  kurirRetur VARCHAR(30) NULL,
  noResiRetur VARCHAR(40) NULL,
  tanggalKirimRetur DATE NULL,
  jumlahRefund DECIMAL(12,2) NULL,
  buktiRefund VARCHAR(255) NULL,
  tanggalRefund DATETIME NULL,
  PRIMARY KEY (returNo),
  UNIQUE (detailNo),
  CHECK (jenis IN ('Retur', 'Komplain')),
  CHECK (statusRetur IN ('Diajukan', 'Diproses', 'Menunggu Barang', 'Barang Dikirim', 'Menunggu Refund', 'Selesai', 'Ditolak')),
  CHECK (jumlahRefund IS NULL OR jumlahRefund > 0),
  FOREIGN KEY (detailNo) REFERENCES DetailPesanan(detailNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (adminNo) REFERENCES Admin(adminNo) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE LaporanKomisi (
  laporanNo INT NOT NULL AUTO_INCREMENT,
  consignerNo INT NOT NULL,
  periodeAwal DATE NOT NULL,
  periodeAkhir DATE NOT NULL,
  tanggalDibuat DATE NOT NULL,
  PRIMARY KEY (laporanNo),
  UNIQUE (consignerNo, periodeAwal, periodeAkhir),
  CHECK (periodeAkhir >= periodeAwal),
  FOREIGN KEY (consignerNo) REFERENCES Consigner(consignerNo) ON UPDATE CASCADE ON DELETE RESTRICT
);
