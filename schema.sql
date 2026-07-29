-- =============================================================================
-- CHERO IMPORTS PERFUMES — Schema do banco (Supabase)
-- Cole este arquivo inteiro no SQL Editor do Supabase e clique em "Run".
-- =============================================================================

-- Tabela de produtos
create table if not exists produtos (
  id            bigint generated always as identity primary key,
  categoria     text not null,          -- ex: "Brand Feminino 25ml"
  ordem         int not null default 0, -- ordem de exibição dentro da categoria
  nome          text not null default '',
  tamanho       text default '',
  preco         numeric(10,2),          -- null = "R$ —" (sem preço definido ainda)
  img           text default '',        -- caminho/URL da imagem
  nota          text default '',
  estoque       int,                    -- null = estoque livre / 0 = esgotado / N = limitado
  ativo         boolean not null default true, -- false = oculto do catálogo
  criado_em     timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

-- Índice para ordenar rápido por categoria
create index if not exists idx_produtos_categoria on produtos (categoria, ordem);

-- Atualiza "atualizado_em" sozinho a cada edição
create or replace function atualizar_timestamp()
returns trigger as $$
begin
  new.atualizado_em = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_atualizar_timestamp on produtos;
create trigger trg_atualizar_timestamp
  before update on produtos
  for each row execute function atualizar_timestamp();

-- =============================================================================
-- SEGURANÇA (Row Level Security)
-- O catálogo (público) só pode LER produtos ativos.
-- Só usuários autenticados (você/sua cliente, logados no painel admin)
-- podem criar, editar ou apagar produtos.
-- =============================================================================
alter table produtos enable row level security;

drop policy if exists "Leitura publica de produtos ativos" on produtos;
create policy "Leitura publica de produtos ativos"
  on produtos for select
  using (ativo = true);

drop policy if exists "Leitura total para logados" on produtos;
create policy "Leitura total para logados"
  on produtos for select
  to authenticated
  using (true);

drop policy if exists "Escrita apenas para logados" on produtos;
create policy "Escrita apenas para logados"
  on produtos for all
  to authenticated
  using (true)
  with check (true);

-- =============================================================================
-- TABELA DE VISUALIZAÇÕES (para o "produto mais visto" do analytics simples)
-- =============================================================================
create table if not exists eventos_produto (
  id          bigint generated always as identity primary key,
  produto_id  bigint references produtos(id) on delete cascade,
  tipo        text not null, -- 'visualizacao' | 'carrinho' | 'pedido'
  criado_em   timestamptz not null default now()
);

alter table eventos_produto enable row level security;

drop policy if exists "Qualquer um pode registrar evento" on eventos_produto;
create policy "Qualquer um pode registrar evento"
  on eventos_produto for insert
  to anon
  with check (true);

drop policy if exists "Leitura de eventos apenas logados" on eventos_produto;
create policy "Leitura de eventos apenas logados"
  on eventos_produto for select
  to authenticated
  using (true);

-- =============================================================================
-- DADOS ATUAIS DO CATÁLOGO (importa o que você já cadastrou no HTML)
-- =============================================================================
insert into produtos (categoria, ordem, nome, tamanho, preco, img, estoque) values
('Brand Feminino 25ml', 1,  '(034) 212 VIP Rose',     '25ML', 80.00, 'brand feminino/(034) 212-vip-rose.png', null),
('Brand Feminino 25ml', 2,  '(126) Good Girl',        '25ML', 80.00, 'brand feminino/(126) Good girl.png', null),
('Brand Feminino 25ml', 3,  '(177) Chloé',            '25ML', 80.00, 'brand feminino/(177)Chloe.png', null),
('Brand Feminino 25ml', 4,  '(402) Erba Pura',        '25ML', 80.00, 'brand feminino/(402) Erba Pura.png', null),
('Brand Feminino 25ml', 5,  '(238) Idôle',            '25ML', 80.00, 'brand feminino/(238) idolê.png', null),
('Brand Feminino 25ml', 6,  '(007) J''adore',         '25ML', 80.00, 'brand feminino/(007)j''adore.png', null),
('Brand Feminino 25ml', 7,  '(012) La Vie Est Belle', '25ML', 80.00, 'brand feminino/(012) la-vi-est-belle.png', null),
('Brand Feminino 25ml', 8,  '(159) Libre',            '25ML', 80.00, 'brand feminino/(159) libre.png', null),
('Brand Feminino 25ml', 9,  '(093) Light Blue',       '25ML', 80.00, 'brand feminino/(093) ligth-blue.png', null),
('Brand Feminino 25ml', 10, '(087) Olympéa',          '25ML', 80.00, 'brand feminino/(087)olympea.png', null),
('Brand Feminino 25ml', 11, '(136) Scandal',          '25ML', 80.00, 'brand feminino/(136)scandel-.png', null),
('Brand Feminino 25ml', 12, '(320) Chloé Naturelle',  '25ML', 80.00, 'brand feminino/(320)Chloe-naturalle.png', null),
('Brand Feminino 25ml', 13, '(391) Valentino',        '25ML', 80.00, 'brand feminino/(391)valentino-.png', null),

('Brand Masculino 25ml', 1, '(005) One Million',       '25ML', 80.00, 'brand masculino/005-one-million.png', null),
('Brand Masculino 25ml', 2, '(008) 212 VIP Men',       '25ML', 80.00, 'brand masculino/008-212vipmem.png', null),
('Brand Masculino 25ml', 3, '(070) Bleu de Chanel',    '25ML', 80.00, 'brand masculino/070-bleu-de-chanel.png', null),
('Brand Masculino 25ml', 4, '(155) Acqua di Giò',      '25ML', 80.00, 'brand masculino/155-acqua-d-gio.png', null),
('Brand Masculino 25ml', 5, '(181) Bad Boy',           '25ML', 80.00, 'brand masculino/181-bad-boy.png', null),
('Brand Masculino 25ml', 6, '(212) 212 VIP Black',     '25ML', 80.00, 'brand masculino/212-vip-black.png', null),
('Brand Masculino 25ml', 7, '(350) Invictus Platinum', '25ML', 80.00, 'brand masculino/350-invictusplantinum.png', null),
('Brand Masculino 25ml', 8, '(433) YSL Myself',        '25ML', 80.00, 'brand masculino/433-ysl-myself.png', null),
('Brand Masculino 25ml', 9, '(100) Sauvage',           '25ML', 80.00, 'brand masculino/(100) sauvage.png', null),
('Brand Masculino 25ml', 10,'(116) Invictus',          '25ML', 80.00, 'brand masculino/(116)invictus.png', null),
('Brand Masculino 25ml', 11,'(296) Phantom',           '25ML', 80.00, 'brand masculino/(296) Phantom.png', null),

('Arábica 25ml', 1, 'Asad',        '25ML', 100.00, 'arabic/a001 asad.png', null),
('Arábica 25ml', 2, 'Yara',        '25ML', 100.00, 'arabic/a002 yara.png', null),
('Arábica 25ml', 3, 'Khamrah',     '25ML', 100.00, 'arabic/a005 khamrah.png', null),
('Arábica 25ml', 4, 'Fakhar Rosa', '25ML', 100.00, 'arabic/a006 fakh rosa.png', null),
('Arábica 25ml', 5, 'Fakhar Black','25ML', 100.00, 'arabic/a007 fakh black.png', null),
('Arábica 25ml', 6, 'Sabah',       '25ML', 100.00, 'arabic/a014 sabah.png', null),
('Arábica 25ml', 7, 'Club de Nuit','25ML', 100.00, 'arabic/a028 club de nuit.png', null);
