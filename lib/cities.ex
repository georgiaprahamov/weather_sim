defmodule WeatherSim.Cities do
  @cities [
    sofia: %{name: "София", lat: 42.6977, lon: 23.3219, type: :bulgaria},
    plovdiv: %{name: "Пловдив", lat: 42.1354, lon: 24.7453, type: :bulgaria},
    varna: %{name: "Варна", lat: 43.2141, lon: 27.9147, type: :bulgaria},
    burgas: %{name: "Бургас", lat: 42.5048, lon: 27.4626, type: :bulgaria},
    ruse: %{name: "Русе", lat: 43.8489, lon: 25.9549, type: :bulgaria},
    stara_zagora: %{name: "Стара Загора", lat: 42.4258, lon: 25.6345, type: :bulgaria},
    pleven: %{name: "Плевен", lat: 43.4170, lon: 24.6067, type: :bulgaria},
    sliven: %{name: "Сливен", lat: 42.6817, lon: 26.3229, type: :bulgaria},
    dobrich: %{name: "Добрич", lat: 43.5726, lon: 27.8273, type: :bulgaria},
    shumen: %{name: "Шумен", lat: 43.2712, lon: 26.9361, type: :bulgaria},
    pernik: %{name: "Перник", lat: 42.6052, lon: 23.0378, type: :bulgaria},
    haskovo: %{name: "Хасково", lat: 41.9344, lon: 25.5554, type: :bulgaria},
    pazardzhik: %{name: "Пазарджик", lat: 42.1928, lon: 24.3336, type: :bulgaria},
    blagoevgrad: %{name: "Благоевград", lat: 42.0209, lon: 23.0943, type: :bulgaria},
    veliko_tarnovo: %{name: "Велико Търново", lat: 43.0757, lon: 25.6172, type: :bulgaria},
    gabrovo: %{name: "Габрово", lat: 42.8740, lon: 25.3187, type: :bulgaria},
    vratsa: %{name: "Враца", lat: 43.2102, lon: 23.5529, type: :bulgaria},
    kyustendil: %{name: "Кюстендил", lat: 42.2839, lon: 22.6906, type: :bulgaria},
    montana: %{name: "Монтана", lat: 43.4125, lon: 23.2250, type: :bulgaria},
    lovech: %{name: "Ловеч", lat: 43.1370, lon: 24.7175, type: :bulgaria},
    silistra: %{name: "Силистра", lat: 44.1148, lon: 27.2672, type: :bulgaria},
    razgrad: %{name: "Разград", lat: 43.5244, lon: 26.5256, type: :bulgaria},
    targovishte: %{name: "Търговище", lat: 43.2541, lon: 26.5700, type: :bulgaria},
    yambol: %{name: "Ямбол", lat: 42.4820, lon: 26.5050, type: :bulgaria},
    kardzhali: %{name: "Кърджали", lat: 41.6389, lon: 25.3670, type: :bulgaria},
    smolyan: %{name: "Смолян", lat: 41.5744, lon: 24.6917, type: :bulgaria},
    vidin: %{name: "Видин", lat: 43.9900, lon: 22.8700, type: :bulgaria},
    
    # Neighbouring capitals
    bucharest: %{name: "Букурещ", lat: 44.4323, lon: 26.1063, type: :neighbor},
    belgrade: %{name: "Белград", lat: 44.7872, lon: 20.4573, type: :neighbor},
    skopje: %{name: "Скопие", lat: 41.9965, lon: 21.4314, type: :neighbor},
    athens: %{name: "Атина", lat: 37.9838, lon: 23.7275, type: :neighbor},
    ankara: %{name: "Анкара", lat: 39.9334, lon: 32.8597, type: :neighbor},
    pristina: %{name: "Прищина", lat: 42.6629, lon: 21.1655, type: :neighbor}
  ]

  @doc """
  Returns all configured cities as a keyword list.
  """
  def all, do: @cities

  @doc """
  Finds a city by its string key or atom.
  """
  def find(key) when is_binary(key) do
    atom_key =
      try do
        String.to_existing_atom(key)
      rescue
        ArgumentError -> String.to_atom(key)
      end
    find(atom_key)
  end

  def find(key) when is_atom(key) do
    Keyword.get(@cities, key)
  end
end
