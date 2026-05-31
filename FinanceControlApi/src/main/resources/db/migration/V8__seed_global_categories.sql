INSERT INTO categories (id, name, sf_symbol, default_bucket, color_hex, user_id) VALUES
  (gen_random_uuid(), 'Alimentação',  'fork.knife',               'needs', '#5B8FD6', NULL),
  (gen_random_uuid(), 'Moradia',      'house.fill',               'needs', '#5B8FD6', NULL),
  (gen_random_uuid(), 'Transporte',   'car.fill',                 'needs', '#5B8FD6', NULL),
  (gen_random_uuid(), 'Saúde',        'heart.fill',               'needs', '#5B8FD6', NULL),
  (gen_random_uuid(), 'Lazer',        'gamecontroller.fill',      'wants', '#B57FBF', NULL),
  (gen_random_uuid(), 'Vestuário',    'tshirt.fill',              'wants', '#B57FBF', NULL),
  (gen_random_uuid(), 'Assinaturas',  'play.rectangle.fill',      'wants', '#B57FBF', NULL),
  (gen_random_uuid(), 'Poupança',     'banknote.fill',            'save',  '#5BB88A', NULL),
  (gen_random_uuid(), 'Investimentos','chart.line.uptrend.xyaxis','save',  '#5BB88A', NULL),
  (gen_random_uuid(), 'Tecnologia',   'laptopcomputer',           'wants', '#B57FBF', NULL);
