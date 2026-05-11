import pandas as pd
import json
import numpy as np
import matplotlib.pyplot as plt

with open('paper_tests/simulation/results/timebreaks.json') as f:
    timebreaks_results = json.load(f)

methods_vec = ["pelt1", "pelt2", "kernel1", "kernel2", "bins1", "bins2"]
    
#create empty data frame with columns precision, recall, randindex, hausdorff
df_vec = []
for method in methods_vec:
    df_vec.append(pd.read_csv('paper_tests/simulation/results/' + method + '.csv'))

def evaluate_l(i, timebreaks_results, len_y):
    y_str = 'y' + str(i)
    bkps = bpoints[y_str]
    bkps = bkps + [len_y]
    result = timebreaks_results[y_str]
    result = result + [len_y]
    p, r = precision_recall(bkps, result, 2)
    r_index = randindex(bkps, result)
    if len(result) == 1:
        hausd = len(y1)
    else:
        hausd = hausdorff(bkps, result)
    return p, r, r_index, hausd
 
df2 = pd.DataFrame(columns=['precision', 'recall', 'randindex', 'hausdorff'])
for i in range(50):
    print(i)
    y_str = 'y' + str(i + 1)
    y1 = list(data[y_str])
    #remove nan values
    y1 = [x for x in y1 if str(x) != 'nan']
    p, r, r_index, hausd = evaluate_l(i + 1, timebreaks_results, len(y1))
    new_row = pd.DataFrame({'precision': [p], 'recall': [r], 'randindex': [r_index], 'hausdorff': [hausd]})
    df2 = pd.concat([df2, new_row], ignore_index=True)

df2 = df2.apply(pd.to_numeric)


precision_df = pd.DataFrame()
precision_df["Proposed Model"] = df2["precision"]
precision_df["Pelt1"] = df_vec[0]["precision"]
precision_df["Pelt2"] = df_vec[1]["precision"]
precision_df["Kernel1"] = df_vec[2]["precision"]
precision_df["Kernel2"] = df_vec[3]["precision"]
precision_df["Bins1"] = df_vec[4]["precision"]
precision_df["Bins2"] = df_vec[5]["precision"]

recall_df = pd.DataFrame()
recall_df["Proposed Model"] = df2["recall"]
recall_df["Pelt1"] = df_vec[0]["recall"]
recall_df["Pelt2"] = df_vec[1]["recall"]
recall_df["Kernel1"] = df_vec[2]["recall"]
recall_df["Kernel2"] = df_vec[3]["recall"]
recall_df["Bins1"] = df_vec[4]["recall"]
recall_df["Bins2"] = df_vec[5]["recall"]

randindex_df = pd.DataFrame()
randindex_df["Proposed Model"] = df2["randindex"]
randindex_df["Pelt1"] = df_vec[0]["randindex"]
randindex_df["Pelt2"] = df_vec[1]["randindex"]
randindex_df["Kernel1"] = df_vec[2]["randindex"]
randindex_df["Kernel2"] = df_vec[3]["randindex"]
randindex_df["Bins1"] = df_vec[4]["randindex"]
randindex_df["Bins2"] = df_vec[5]["randindex"]

hausdorff_df = pd.DataFrame()
hausdorff_df["Proposed Model"] = df2["hausdorff"]
hausdorff_df["Pelt1"] = df_vec[0]["hausdorff"]
hausdorff_df["Pelt2"] = df_vec[1]["hausdorff"]
hausdorff_df["Kernel1"] = df_vec[2]["hausdorff"]
hausdorff_df["Kernel2"] = df_vec[3]["hausdorff"]
hausdorff_df["Bins1"] = df_vec[4]["hausdorff"]
hausdorff_df["Bins2"] = df_vec[5]["hausdorff"]


import pandas as pd
import matplotlib.pyplot as plt

def get_b(df, tit):
    plt.figure(figsize=(10, 6))
    box = plt.boxplot([df[col] for col in df.columns], patch_artist=True, labels=df.columns)
    # Customizing colors
    colors = ['#2F4F4F', '#4B0082', '#556B2F', '#8B4513', '#483D8B', '#800000', '#2E8B57']  # DarkSlateGray, Indigo, DarkOliveGreen, SaddleBrown, DarkSlateBlue, Maroon, SeaGreen
    for patch, color in zip(box['boxes'], colors):
        patch.set_facecolor(color)
    # Customize other plot elements
    for whisker in box['whiskers']:
        whisker.set(color='black', linewidth=1.5, linestyle="--")
    for cap in box['caps']:
        cap.set(color='black', linewidth=2)
    for median in box['medians']:
        median.set(color='yellow', linewidth=2)
    for flier in box['fliers']:
        flier.set(marker='o', color='red', alpha=0.5)
    # Set plot title and labels
    plt.title(tit)
    plt.xlabel('Model')
    plt.ylabel('Values')
    # Display the plot
    plt.show()

get_b(precision_df, "Precision")
get_b(recall_df, "Recall")
get_b(randindex_df, "RandIndex")
get_b(hausdorff_df, "Hausdorff")


# get averages 
hausdorff_df["Pelt1"] = df_vec[0]["hausdorff"]
hausdorff_df["Pelt2"] = df_vec[1]["hausdorff"]
hausdorff_df["Kernel1"] = df_vec[2]["hausdorff"]
hausdorff_df["Kernel2"] = df_vec[3]["hausdorff"]
hausdorff_df["Bins1"] = df_vec[4]["hausdorff"]
hausdorff_df["Bins2"] = df_vec[5]["hausdorff"]
def get_df_avg(df):
    m_df = pd.DataFrame()
    m_df["Proposed Model"] = [np.mean(df["Proposed Model"])]
    m_df["Pelt1"] = [np.mean(df["Pelt1"])]
    m_df["Pelt2"] = [np.mean(df["Pelt2"])]
    m_df["Kernel1"] = [np.mean(df["Kernel1"])]
    m_df["Kernel2"] = [np.mean(df["Kernel2"])]
    m_df["Bins1"] = [np.mean(df["Bins1"])]
    m_df["Bins2"] = [np.mean(df["Bins2"])]
    return m_df


get_df_avg(precision_df)
get_df_avg(recall_df)
get_df_avg(randindex_df)
get_df_avg(hausdorff_df)