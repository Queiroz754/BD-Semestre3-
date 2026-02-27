 --CREATE DATABASE ROYAL_GAMES;
 --GO
 
 --USE ROYAL_GAMES;
 --GO

CREATE TABLE Usuario (
	UsuarioID INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(60) NOT NULL,
	Email VARCHAR(150) UNIQUE NOT NULL,
	Senha VARBINARY(32) NOT NULL,
	-- Por padrão, o usuário virá ativo
	-- StatusUsuario = 1 (ativo)
	-- StatusUsuario = 0 (inativo)
	StatusUsuario BIT DEFAULT 1
);
GO

CREATE TABLE Produto (
	ProdutoID INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(60) NOT NULL,
	Descricao NVARCHAR(MAX),
	Preco DECIMAL(10,2),
	IMG VARBINARY(MAX),
	StatusProduto BIT,
	UsuarioID INT FOREIGN KEY REFERENCES Usuario(UsuarioID)
);
GO

 CREATE TABLE Log_AlteracaoProduto (
	Log_AlteracaoProdutoID INT PRIMARY KEY IDENTITY,
	DataAlteracao DATETIME2,
	NomeAnteior VARCHAR(100),
	PrecoAnterior DECIMAL(10,2),
	ProdutoID INT FOREIGN KEY REFERENCES Produto(ProdutoID) 
 );
 GO

 CREATE TABLE FaixaEtaria (
	FaixaEtariaID INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(100)
 );
 GO

 CREATE TABLE Categoria (
	CategoriaID INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(50)
 );
 GO

 CREATE TABLE Plataforma (
	PlataformaID INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(100)
 );
 GO

 CREATE TABLE FaixaEtariaProduto(
	FaixaEtariaID INT NOT NULL,
	ProdutoID INT NOT NULL

	CONSTRAINT PK_FaixaEtariaProduto PRIMARY KEY (FaixaEtariaID,ProdutoID),
	CONSTRAINT FK_FaixaEtariaProduto_Produto FOREIGN KEY (ProdutoID)
		REFERENCES Produto(ProdutoID) ON DELETE CASCADE,
	CONSTRAINT FK_FaixaEtariaProduto_FaixaEtaria FOREIGN KEY (FaixaEtariaID) 
		REFERENCES FaixaEtaria (FaixaEtariaID) ON DELETE CASCADE
 );
 GO

  CREATE TABLE CategoriaProduto(
	CategoriaID INT NOT NULL,
	ProdutoID INT NOT NULL

	CONSTRAINT PK_CategoriaProduto PRIMARY KEY (CategoriaID,ProdutoID),
	CONSTRAINT FK_CategoriaProduto_Produto FOREIGN KEY (ProdutoID)
		REFERENCES Produto(ProdutoID) ON DELETE CASCADE,
	CONSTRAINT FK_CategoriaProduto_Categoria FOREIGN KEY (CategoriaID) 
		REFERENCES Categoria (CategoriaID) ON DELETE CASCADE
 );
 GO

 
  CREATE TABLE PlataformaProduto(
	PlataformaID INT NOT NULL,
	ProdutoID INT NOT NULL

	CONSTRAINT PK_PlataformaProduto PRIMARY KEY (PlataformaID,ProdutoID),
	CONSTRAINT FK_PlataformaProduto_Produto FOREIGN KEY (ProdutoID)
		REFERENCES Produto(ProdutoID) ON DELETE CASCADE,
	CONSTRAINT FK_PlataformaProduto_Plataforma FOREIGN KEY (PlataformaID) 
		REFERENCES Plataforma (PlataformaID) ON DELETE CASCADE
 );
 GO

 -- Criando nossas triggers:
	-- DELETE -> EXCLUIR O USUARIO = INATIVAR O USUARIO!!! StatusUsuario = 0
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

-- TODA VEZ QUE ALTERARMOS A TABELA PRODUTO = CRIAR UM REGISTRO NA TABELA LOG
	CREATE TRIGGER trg_AlteracaoProduto
	ON Produto
	AFTER UPDATE
	AS
	BEGIN
		INSERT INTO Log_AlteracaoProduto(DataAlteracao, ProdutoID, 
													NomeAnteior, PrecoAnterior)
		SELECT GETDATE(), ProdutoID, Nome, Preco FROM deleted 
	END
	GO

	-- DELETE -> EXCLUIR O PRODUTO = INATIVAR O PRODUTO!!! StatusProduto = 0
	CREATE TRIGGER trg_ExclusaoProduto
	ON Produto
	INSTEAD OF DELETE
	AS
	BEGIN
		UPDATE p SET StatusProduto = 0
		FROM Produto p
		INNER JOIN deleted d 
			ON d.ProdutoID = p.ProdutoID;
	END
	GO