-- CRIANDO TABELAS DE PREPARAÇÃO, QUE É ONDE IREI INSERIR OS DADOS EM FORMATO CSV
----Tabela de clientes:
CREATE TABLE portfolio1.clientes (
    cliente_id INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    idade INT,
    cidade VARCHAR(50),
    estado CHAR(2)
);
----Tabela de produtos
CREATE TABLE portfolio1.produtos (
    produto_id INT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    preco DECIMAL(10,2) NOT NULL
);
----Tabela de vendas
CREATE TABLE portfolio1.vendas (
    venda_id INT PRIMARY KEY,
    cliente_id INT NOT NULL,
    produto_id INT NOT NULL,
    data_venda DATE NOT NULL,
    quantidade INT NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL
);

-- ANALIZANDO OS DADOS ATRAVÉS DE CONSULTAS SQL
---- 1. Total de vendas por Mês/Ano:
select 
	EXTRACT(YEAR FROM data_venda) as ano,
	TO_CHAR(date_trunc('month', data_venda), 'month') as mes,
	count(*) as vendas_por_mes
from portfolio1.vendas
group by ano, mes
order by ano, mes

select 
	EXTRACT(YEAR FROM data_venda) as ano,
	date_trunc('month', data_venda)::date as mes,
	TO_CHAR(date_trunc('month', data_venda), 'month') as nome_mes,
	count(*) as vendas_por_mes
from portfolio1.vendas
group by ano, mes, nome_mes
order by ano, mes

select
	EXTRACT(YEAR FROM data_venda) as ano,
	count(*) as vendas_por_ano
from portfolio1.vendas
group by ano
order by ano

---- 2. Top 5 produtos mais vendidos:
select
	pro.nome_produto,
	sum(quantidade) as quantidade_vendida
from portfolio1.produtos as pro
left join portfolio1.vendas as ven
on pro.produto_id = ven.produto_id
group by pro.nome_produto
order by quantidade_vendida desc
LIMIT 5

---- 3. Receita total por categoria de produto
select
	pro.categoria,
	sum(valor_total) as receita_total
from portfolio1.produtos as pro
left join portfolio1.vendas as ven
on pro.produto_id = ven.produto_id
group by categoria
order by receita_total desc

---- 4. Ticket médio por cliente
----- ticket medio geral
SELECT 
    ROUND(SUM(valor_total) / COUNT(venda_id),4) AS ticket_medio
FROM portfolio1.vendas;
----- ticket medio por clientes
SELECT 
	cli.nome,
	ven.cliente_id, 
    SUM(valor_total) / COUNT(venda_id) AS ticket_medio_cliente
FROM portfolio1.vendas as ven
left join portfolio1.clientes as cli
on ven.cliente_id = cli.cliente_id
GROUP BY cli,nome ,ven.cliente_id
order by ticket_medio_cliente desc
----- ticket medio por mes
SELECT 
    EXTRACT(YEAR FROM data_venda) AS ano,
    EXTRACT(MONTH FROM data_venda) AS mes,
    SUM(valor_total) / COUNT(venda_id) AS ticket_medio
FROM portfolio1.vendas
GROUP BY ano, mes
ORDER BY ano, mes;


---- 5. Ranking de clientes que mais compraram
select
	cli.nome,
	sum(ven.quantidade) as quantidade_compras_feitas,
	sum(ven.valor_total) as valor_gasto
from portfolio1.clientes as cli
left join portfolio1.vendas as ven
on cli.cliente_id = ven.cliente_id
where ven.quantidade is not null
group by cli.nome
order by quantidade_compras_feitas desc

---- 6. Vendas por estado/cidade
------ por cidade
select
	cli.cidade,
	cli.estado,
	sum(ven.quantidade) as vendas_por_cidade
from portfolio1.clientes as cli
left join portfolio1.vendas as ven
on cli.cliente_id = ven.cliente_id
where ven.quantidade is not null
group by  cli.cidade, cli.estado
order by vendas_por_cidade desc

------ por estado
select
	cli.estado,
	est.nome,
	cli.cidade,
	sum(ven.quantidade) as vendas_por_estado
from portfolio1.clientes as cli
left join portfolio1.vendas as ven
on cli.cliente_id = ven.cliente_id
left join portfolio1.estados as est
on cli.estado = est.sigla
where ven.quantidade is not null
group by cli.estado, est.nome, cli.cidade
order by vendas_por_estado desc

---- criando uma tabela para os nomes dos estados para que o gráfico de mapa do power bi localize os estados
CREATE TABLE portfolio1.estados (
    sigla CHAR(2) PRIMARY KEY,
    nome VARCHAR(20) NOT NULL
);

INSERT INTO portfolio1.estados VALUES
('AC', 'Acre'),
('AL', 'Alagoas'),
('AM', 'Amazonas'),
('AP', 'Amapá'),
('BA', 'Bahia'),
('CE', 'Ceará'),
('DF', 'Distrito Federal'),
('ES', 'Espírito Santo'),
('GO', 'Goiás'),
('MA', 'Maranhão'),
('MG', 'Minas Gerais'),
('MS', 'Mato Grosso do Sul'),
('MT', 'Mato Grosso'),
('PA', 'Pará'),
('PB', 'Paraíba'),
('PE', 'Pernambuco'),
('PI', 'Piauí'),
('PR', 'Paraná'),
('RJ', 'Rio de Janeiro'),
('RN', 'Rio Grande do Norte'),
('RO', 'Rondônia'),
('RR', 'Roraima'),
('RS', 'Rio Grande do Sul'),
('SC', 'Santa Catarina'),
('SE', 'Sergipe'),
('SP', 'São Paulo'),
('TO', 'Tocantins');
