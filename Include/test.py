import pandas as pd

df = pd.DataFrame({'A': [1, 2, 3], 'B': [4, 5, 6]})
df.to_csv('../data/temp.csv', index=False)

df2 = pd.read_csv('../data/temp.csv')
df2.head(n=2)

