CREATE DATABASE OrganizacaoDeEventos;
GO

USE OrganizacaoDeEventos;
GO

CREATE TABLE Local (
 LocalID INT PRIMARY KEY IDENTITY(1,1),
 Rua NVARCHAR(120) NOT NULL,
 Numero NVARCHAR(10) NOT NULL,
 Bairro NVARCHAR(120) NOT NULL,
 Cidade NVARCHAR(120) NOT NULL,
 Estado NVARCHAR(120) NOT NULL,
 CEP NVARCHAR(20) NOT NULL
);
GO

CREATE TABLE Usuario (
    UsuarioID INT PRIMARY KEY IDENTITY(1,1),
    Nome NVARCHAR(60) NOT NULL,
    Email NVARCHAR(150) NOT NULL,
    Senha VARBINARY(32) NOT NULL,
    TipoUsuario INT NOT NULL,
    StatusUsuario BIT DEFAULT 1,
    PrimeiroAcesso BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Especilidade (
    IDUsuario INT FOREIGN KEY REFERENCES Usuario(UsuarioID),
    Especialidade NVARCHAR(120) NOT NULL
);
GO

CREATE TABLE Evento (
    EventeID INT PRIMARY KEY IDENTITY(1,1),
    Nome NVARCHAR(120) NOT NULL,
    Data DATE NOT NULL,
    IDPalestrante INT FOREIGN KEY REFERENCES Usuario(UsuarioID),
    IDLocal INT FOREIGN KEY REFERENCES Local(LocalID)
);
GO

CREATE TABLE Inscricoes (
    InscricoesID INT PRIMARY KEY IDENTITY(1,1), 
    IDUsuario INT FOREIGN KEY REFERENCES Usuario(UsuarioID),
    IDEvento INT FOREIGN KEY REFERENCES Evento(EventeID)
);
GO

CREATE TRIGGER trg_ExclusaoUsuario
ON Usuario
INSTEAD OF DELETE
AS
BEGIN
    UPDATE a SET StatusUsuario = 0
    FROM Usuario a
    INNER JOIN deleted d
        ON d.UsuarioID = a.UsuarioID;
    END
    GO