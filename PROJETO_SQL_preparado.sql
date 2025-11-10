-- CRIAÇÃO DO BANCO
CREATE DATABASE IF NOT EXISTS ecommerce
  DEFAULT CHARACTER SET = utf8mb4
  DEFAULT COLLATE = utf8mb4_unicode_ci;
USE ecommerce;

-- TABELA CLIENTE
CREATE TABLE IF NOT EXISTS cliente (
  id_cliente INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  tipo ENUM('PF','PJ') NOT NULL,
  cpf_cnpj VARCHAR(18) UNIQUE NOT NULL,
  email VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA ENDERECO
CREATE TABLE IF NOT EXISTS endereco (
  id_endereco INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  rua VARCHAR(100),
  cidade VARCHAR(50),
  estado VARCHAR(50),
  cep VARCHAR(10),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX (id_cliente)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA FORNECEDOR
CREATE TABLE IF NOT EXISTS fornecedor (
  id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  cnpj VARCHAR(18) UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA PRODUTO
CREATE TABLE IF NOT EXISTS produto (
  id_produto INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  preco DECIMAL(10,2) NOT NULL CHECK (preco >= 0),
  estoque INT NOT NULL DEFAULT 0 CHECK (estoque >= 0),
  id_fornecedor INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX (id_fornecedor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA PEDIDO
CREATE TABLE IF NOT EXISTS pedido (
  id_pedido INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  data_pedido DATE NOT NULL,
  status_pedido ENUM('Pendente','Enviado','Entregue','Cancelado','Aguardando Pagamento') DEFAULT 'Pendente',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX (id_cliente)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA ITEM_PEDIDO
CREATE TABLE IF NOT EXISTS item_pedido (
  id_item INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  id_produto INT NOT NULL,
  quantidade INT NOT NULL CHECK (quantidade > 0),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX (id_pedido),
  INDEX (id_produto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA PAGAMENTO
CREATE TABLE IF NOT EXISTS pagamento (
  id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  forma_pagamento ENUM('Cartão de Crédito','Boleto','Pix','Transferência') NOT NULL,
  valor DECIMAL(10,2) NOT NULL CHECK (valor >= 0),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX (id_pedido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TABELA ENTREGA
CREATE TABLE IF NOT EXISTS entrega (
  id_entrega INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  codigo_rastreio VARCHAR(50),
  status_entrega ENUM('Preparando envio','A caminho','Entregue') DEFAULT 'Preparando envio',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX (id_pedido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- INSERINDO DADOS DE TESTE
INSERT INTO cliente (nome, tipo, cpf_cnpj, email) VALUES
('Felipe', 'PF', '111.111.111-11', 'felipe@email.com'),
('Loja Mecânica LTDA', 'PJ', '22.222.222/0001-22', 'contato@lojamecanica.com'),
('Maria Silva', 'PF', '333.333.333-33', 'maria@email.com');

INSERT INTO fornecedor (nome, cnpj) VALUES
('Fornecedor A', '33.333.333/0001-33'),
('Fornecedor B', '44.444.444/0001-44');

INSERT INTO produto (nome, preco, estoque, id_fornecedor) VALUES
('Óleo Lubrificante', 45.90, 100, 1),
('Filtro de Ar', 30.00, 200, 2),
('Pneu 175/65 R14', 320.00, 50, 1);

INSERT INTO pedido (id_cliente, data_pedido, status_pedido) VALUES
(1, '2025-11-01', 'Enviado'),
(2, '2025-11-02', 'Entregue'),
(1, '2025-11-03', 'Aguardando Pagamento');

INSERT INTO item_pedido (id_pedido, id_produto, quantidade) VALUES
(1, 1, 2),
(1, 2, 1),
(2, 1, 5),
(3, 3, 2);

INSERT INTO pagamento (id_pedido, forma_pagamento, valor) VALUES
(1, 'Cartão de Crédito', 121.80),
(2, 'Boleto', 229.50),
(3, 'Pix', 640.00);

INSERT INTO entrega (id_pedido, codigo_rastreio, status_entrega) VALUES
(1, 'BR123456789', 'A caminho'),
(2, 'BR987654321', 'Entregue'),
(3, 'BR555555555', 'Preparando envio');

-- QUERIES

-- 1. Quantos pedidos foram feitos por cada cliente (usar id + nome)
SELECT c.id_cliente, c.nome, COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
LEFT JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente, c.nome;

-- 2. Relação de produtos, fornecedores e estoques
SELECT pr.nome AS produto, f.nome AS fornecedor, pr.estoque
FROM produto pr
JOIN fornecedor f ON pr.id_fornecedor = f.id_fornecedor;

-- 3. Valor total de cada pedido (atributo derivado)
SELECT p.id_pedido, ROUND(SUM(ip.quantidade * pr.preco),2) AS total_pedido
FROM pedido p
JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
JOIN produto pr ON ip.id_produto = pr.id_produto
GROUP BY p.id_pedido;

-- 4. Clientes com mais de 1 pedido (HAVING)
SELECT c.id_cliente, c.nome, COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente, c.nome
HAVING COUNT(p.id_pedido) > 1;

-- 5. Pedidos e status de entrega (incluir pedidos sem entrega -> LEFT JOIN)
SELECT c.nome AS cliente, p.id_pedido, e.status_entrega, e.codigo_rastreio
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
LEFT JOIN entrega e ON p.id_pedido = e.id_pedido
ORDER BY p.id_pedido;
