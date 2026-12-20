# City Pulse Lab

Обираємо 3–5 парків Нью-Йорка для міських подій: доступність, метро, ресторани поруч, населення, баланс між районами.

## Команда

| Учасник | Роль |
|---|---|
| Oleksii Timofieiev | очищення парків, ознаки локацій (`location_features`) |
| Максим (Muzhyk) | очищення метро, модель оцінювання `LocationScorer` |
| Сергій Орлов | очищення ресторанів, населення поруч з парками (перепис 2020) |
| Nora Audonnet | очищення населення, мапа |
| Nazar Shulak | EDA, перевірка `subway_accessibility` |


AI-інструменти: [AI_LOG.md](AI_LOG.md).


## Запуск

1. Очищення -> `clean_data/`: [otimofie.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/otimofie.ipynb), [muzh1k_oops_ipynb.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/muzh1k_oops_ipynb.ipynb), [Orlov_python_hackathon.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/Orlov_python_hackathon.ipynb), [noraaudonnet.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/noraaudonnet.ipynb), [nazarshulak.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/nazarshulak.ipynb)
2. Ознаки -> `features/`: [location_features.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/location_features.ipynb)
3. EDA: [nazarshulak.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/nazarshulak.ipynb)
4. Населення поруч з парками: [Orlov_python_hackathon.ipynb](https://colab.research.google.com/github/OleksiiTimofieiev/Python-AI-Hackathon/blob/main/Orlov_python_hackathon.ipynb)

## Дані

- [set-python-hackathon-data](https://github.com/masters24-cloud/set-python-hackathon-data): `parks`, `subway_stations`, `restaurants`, `population_by_zip`, `subway_accessibility` (14:00).
- US Census Bureau, перепис 2020: `clean_data/2020_gaz_tracts_36.txt` - координати переписних ділянок штату NY ([Gazetteer Files](https://www.census.gov/geographies/reference-files/time-series/geo/gazetteer-files.html)); `clean_data/nyc_census_tract_population_2020.json` - населення за ділянками (Census API, Decennial Census 2020).

## Проблеми в даних

- **parks** (2 122 ->  1 849): 61 дублікат, 41 без району, 61 площа в м² замість акрів (поділили на 4 046,9), 51 без площі/координат/waterfront, 3 з чужим ZIP, 124 непідхожі типи (Lot, Cemetery…) - видалено або виправлено.
- **subway_stations** (496): 19 переплутаних lat/lon - поміняли місцями; коди районів -> повні назви.
- **restaurants** (31 506 -> 30 477): 18 написань району -> 5 назв; 888 без координат або поза NYC - видалено; дата `1900-01-01` (4 148) -> пропуск; 142 закриті - видалено.
- **population_by_zip** (178 -> 177): числа як текст (`"23,072"`) -> число; 4 пропуски -> медіана району; фіктивний ZIP 99999 - видалено.
- **subway_accessibility** (496): перевірено (унікальні id, `ada` ∈ {0,1,2}, узгоджена з напрямками) - проблем немає.

## Методологія

Критерії: станції метро в 800 м, ресторани в 500 м, площа, населення.

EDA: найменше парків на мешканця в Брукліні (1,6 акра / 1 000), найбільше на Стейтен-Айленді (15,9). Парків біля метро (800 м): Мангеттен 95%, Квінс 38%, Стейтен-Айленд 25%.

---

Локально: `make activate` (створює `.venv` з `requirements.txt`), `make help` — усі команди.
