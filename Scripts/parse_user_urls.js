const fs = require('fs');

const input = `
Bulgaristan
https://www.edisontd.nl/document-details/10322
https://www.edisontd.nl/document-details/9749
https://www.edisontd.nl/document-details/8414
https://www.edisontd.nl/document-details/8416
https://www.edisontd.nl/document-details/5394
https://www.edisontd.nl/document-details/6815
https://www.edisontd.nl/document-details/6814
https://www.edisontd.nl/document-details/6813
https://www.edisontd.nl/document-details/8415
https://www.edisontd.nl/document-details/8418
https://www.edisontd.nl/document-details/7748
https://www.edisontd.nl/document-details/6822
https://www.edisontd.nl/document-details/8962
https://www.edisontd.nl/document-details/8740
https://www.edisontd.nl/document-details/8745
https://www.edisontd.nl/document-details/8742
https://www.edisontd.nl/document-details/9751

Kanada
https://www.edisontd.nl/document-details/9514
https://www.edisontd.nl/document-details/4733
https://www.edisontd.nl/document-details/9512
https://www.edisontd.nl/document-details/9515
https://www.edisontd.nl/document-details/9511
https://www.edisontd.nl/document-details/9516
https://www.edisontd.nl/document-details/6827
https://www.edisontd.nl/document-details/9799
https://www.edisontd.nl/document-details/9767
https://www.edisontd.nl/document-details/9513
https://www.edisontd.nl/document-details/9798
https://www.edisontd.nl/document-details/9517
https://www.edisontd.nl/document-details/9122
https://www.edisontd.nl/document-details/9942
https://www.edisontd.nl/document-details/8949

çin
https://www.edisontd.nl/document-details/9602
https://www.edisontd.nl/document-details/9286
https://www.edisontd.nl/document-details/9677
https://www.edisontd.nl/document-details/8883
https://www.edisontd.nl/document-details/4938
https://www.edisontd.nl/document-details/7392
https://www.edisontd.nl/document-details/9755
https://www.edisontd.nl/document-details/8402

hırvatistan
https://www.edisontd.nl/document-details/9041
https://www.edisontd.nl/document-details/10314
https://www.edisontd.nl/document-details/9043
https://www.edisontd.nl/document-details/9042
https://www.edisontd.nl/document-details/9023
https://www.edisontd.nl/document-details/9070
https://www.edisontd.nl/document-details/5759
https://www.edisontd.nl/document-details/5577
https://www.edisontd.nl/document-details/6798
https://www.edisontd.nl/document-details/4778
https://www.edisontd.nl/document-details/5964
https://www.edisontd.nl/document-details/5655
https://www.edisontd.nl/document-details/8809
https://www.edisontd.nl/document-details/6878
https://www.edisontd.nl/document-details/7660
https://www.edisontd.nl/document-details/7603

Güney Kıbrıs
https://www.edisontd.nl/document-details/9211
https://www.edisontd.nl/document-details/5031
https://www.edisontd.nl/document-details/9201
https://www.edisontd.nl/document-details/9204
https://www.edisontd.nl/document-details/3376
https://www.edisontd.nl/document-details/9203
https://www.edisontd.nl/document-details/4916
https://www.edisontd.nl/document-details/9202
https://www.edisontd.nl/document-details/5941
https://www.edisontd.nl/document-details/4977
https://www.edisontd.nl/document-details/6978
https://www.edisontd.nl/document-details/9212
https://www.edisontd.nl/document-details/9200
https://www.edisontd.nl/document-details/6476

çek cumhuriyeti
https://www.edisontd.nl/document-details/9802
https://www.edisontd.nl/document-details/9622
https://www.edisontd.nl/document-details/3346
https://www.edisontd.nl/document-details/3345
https://www.edisontd.nl/document-details/4120
https://www.edisontd.nl/document-details/9178
https://www.edisontd.nl/document-details/6700
https://www.edisontd.nl/document-details/5023
https://www.edisontd.nl/document-details/9423
https://www.edisontd.nl/document-details/9860
https://www.edisontd.nl/document-details/8336

danimarka
https://www.edisontd.nl/document-details/9397
https://www.edisontd.nl/document-details/9396
https://www.edisontd.nl/document-details/5044
https://www.edisontd.nl/document-details/9464
https://www.edisontd.nl/document-details/9410
https://www.edisontd.nl/document-details/9463
https://www.edisontd.nl/document-details/9467
https://www.edisontd.nl/document-details/9549
https://www.edisontd.nl/document-details/5756
https://www.edisontd.nl/document-details/6842
https://www.edisontd.nl/document-details/8039
https://www.edisontd.nl/document-details/6954
https://www.edisontd.nl/document-details/4957

Estonya
https://www.edisontd.nl/document-details/10267
https://www.edisontd.nl/document-details/9195
https://www.edisontd.nl/document-details/10244
https://www.edisontd.nl/document-details/5789
https://www.edisontd.nl/document-details/5788
https://www.edisontd.nl/document-details/5787
https://www.edisontd.nl/document-details/5786
https://www.edisontd.nl/document-details/5785
https://www.edisontd.nl/document-details/5553
https://www.edisontd.nl/document-details/5055
https://www.edisontd.nl/document-details/9205
https://www.edisontd.nl/document-details/9207
https://www.edisontd.nl/document-details/9206
https://www.edisontd.nl/document-details/10372
https://www.edisontd.nl/document-details/9209
https://www.edisontd.nl/document-details/3667
https://www.edisontd.nl/document-details/3629
https://www.edisontd.nl/document-details/3616
https://www.edisontd.nl/document-details/5256
https://www.edisontd.nl/document-details/9208
https://www.edisontd.nl/document-details/6584
https://www.edisontd.nl/document-details/6582
https://www.edisontd.nl/document-details/6581
https://www.edisontd.nl/document-details/6655
https://www.edisontd.nl/document-details/10209

European Communities
https://www.edisontd.nl/document-details/9648
https://www.edisontd.nl/document-details/7912
https://www.edisontd.nl/document-details/10224
https://www.edisontd.nl/document-details/6608
https://www.edisontd.nl/document-details/6285

Finlandiya
https://www.edisontd.nl/document-details/9499
https://www.edisontd.nl/document-details/9581
https://www.edisontd.nl/document-details/9487
https://www.edisontd.nl/document-details/8151
https://www.edisontd.nl/document-details/9581
https://www.edisontd.nl/document-details/9580
https://www.edisontd.nl/document-details/9560
https://www.edisontd.nl/document-details/9358
https://www.edisontd.nl/document-details/9356
https://www.edisontd.nl/document-details/8631
https://www.edisontd.nl/document-details/8179
https://www.edisontd.nl/document-details/9495
https://www.edisontd.nl/document-details/8170
https://www.edisontd.nl/document-details/6926
https://www.edisontd.nl/document-details/9501
https://www.edisontd.nl/document-details/8248
https://www.edisontd.nl/document-details/9498
https://www.edisontd.nl/document-details/9497
https://www.edisontd.nl/document-details/6885
https://www.edisontd.nl/document-details/9496
https://www.edisontd.nl/document-details/8595
https://www.edisontd.nl/document-details/9576
https://www.edisontd.nl/document-details/9569
https://www.edisontd.nl/document-details/8835
https://www.edisontd.nl/document-details/9578
https://www.edisontd.nl/document-details/8175
https://www.edisontd.nl/document-details/3370
https://www.edisontd.nl/document-details/6933
https://www.edisontd.nl/document-details/5983
https://www.edisontd.nl/document-details/6934
https://www.edisontd.nl/document-details/5642
https://www.edisontd.nl/document-details/5665
https://www.edisontd.nl/document-details/4794
https://www.edisontd.nl/document-details/3373
https://www.edisontd.nl/document-details/8878
https://www.edisontd.nl/document-details/5271
https://www.edisontd.nl/document-details/9562
https://www.edisontd.nl/document-details/9561
https://www.edisontd.nl/document-details/8686

fransa
https://www.edisontd.nl/document-details/8808
https://www.edisontd.nl/document-details/7360
https://www.edisontd.nl/document-details/5319
https://www.edisontd.nl/document-details/9389
https://www.edisontd.nl/document-details/6199
https://www.edisontd.nl/document-details/6884
https://www.edisontd.nl/document-details/4367
https://www.edisontd.nl/document-details/5321
https://www.edisontd.nl/document-details/5299
https://www.edisontd.nl/document-details/6774
https://www.edisontd.nl/document-details/6883
https://www.edisontd.nl/document-details/5551
https://www.edisontd.nl/document-details/5552
https://www.edisontd.nl/document-details/7632
https://www.edisontd.nl/document-details/5653
https://www.edisontd.nl/document-details/9911

gürcistan
https://www.edisontd.nl/document-details/10234
https://www.edisontd.nl/document-details/10186
https://www.edisontd.nl/document-details/8559
https://www.edisontd.nl/document-details/6462
https://www.edisontd.nl/document-details/8640
https://www.edisontd.nl/document-details/6481
https://www.edisontd.nl/document-details/8641
https://www.edisontd.nl/document-details/6482
https://www.edisontd.nl/document-details/8636
https://www.edisontd.nl/document-details/6461
https://www.edisontd.nl/document-details/7389
https://www.edisontd.nl/document-details/6225
https://www.edisontd.nl/document-details/6741
https://www.edisontd.nl/document-details/6703
https://www.edisontd.nl/document-details/6704
https://www.edisontd.nl/document-details/4857
https://www.edisontd.nl/document-details/10272
https://www.edisontd.nl/document-details/8625

Almanya
https://www.edisontd.nl/document-details/9952
https://www.edisontd.nl/document-details/9889
https://www.edisontd.nl/document-details/8317
https://www.edisontd.nl/document-details/8307
https://www.edisontd.nl/document-details/9742
https://www.edisontd.nl/document-details/8273
https://www.edisontd.nl/document-details/7751
https://www.edisontd.nl/document-details/6637
https://www.edisontd.nl/document-details/6570
https://www.edisontd.nl/document-details/6673
https://www.edisontd.nl/document-details/9958
https://www.edisontd.nl/document-details/8322
https://www.edisontd.nl/document-details/6764
https://www.edisontd.nl/document-details/10015
https://www.edisontd.nl/document-details/8315
https://www.edisontd.nl/document-details/5007
https://www.edisontd.nl/document-details/5751
https://www.edisontd.nl/document-details/9954
https://www.edisontd.nl/document-details/9953
https://www.edisontd.nl/document-details/8324
https://www.edisontd.nl/document-details/8313
https://www.edisontd.nl/document-details/7647
https://www.edisontd.nl/document-details/5790
https://www.edisontd.nl/document-details/9955
https://www.edisontd.nl/document-details/8323
https://www.edisontd.nl/document-details/6767
https://www.edisontd.nl/document-details/6841
https://www.edisontd.nl/document-details/5643
https://www.edisontd.nl/document-details/5015
https://www.edisontd.nl/document-details/5081
https://www.edisontd.nl/document-details/3611
https://www.edisontd.nl/document-details/5305
https://www.edisontd.nl/document-details/4301
https://www.edisontd.nl/document-details/6838
https://www.edisontd.nl/document-details/6762
https://www.edisontd.nl/document-details/4975
https://www.edisontd.nl/document-details/5482
https://www.edisontd.nl/document-details/6961
https://www.edisontd.nl/document-details/6893
https://www.edisontd.nl/document-details/5030
https://www.edisontd.nl/document-details/6444
https://www.edisontd.nl/document-details/5009
https://www.edisontd.nl/document-details/5006
https://www.edisontd.nl/document-details/5012
https://www.edisontd.nl/document-details/5011
https://www.edisontd.nl/document-details/5010
https://www.edisontd.nl/document-details/5012
https://www.edisontd.nl/document-details/5011
https://www.edisontd.nl/document-details/5010
https://www.edisontd.nl/document-details/4092
https://www.edisontd.nl/document-details/8654
https://www.edisontd.nl/document-details/7231
https://www.edisontd.nl/document-details/8968
https://www.edisontd.nl/document-details/3333
https://www.edisontd.nl/document-details/8969
https://www.edisontd.nl/document-details/8995
https://www.edisontd.nl/document-details/6960
https://www.edisontd.nl/document-details/6953

yunanistan
https://www.edisontd.nl/document-details/9650
https://www.edisontd.nl/document-details/8683
https://www.edisontd.nl/document-details/8553
https://www.edisontd.nl/document-details/5818
https://www.edisontd.nl/document-details/5417
https://www.edisontd.nl/document-details/9676
https://www.edisontd.nl/document-details/9621
https://www.edisontd.nl/document-details/9698
https://www.edisontd.nl/document-details/9773
https://www.edisontd.nl/document-details/9931
https://www.edisontd.nl/document-details/8555
https://www.edisontd.nl/document-details/8543
https://www.edisontd.nl/document-details/8574
https://www.edisontd.nl/document-details/9772
https://www.edisontd.nl/document-details/8557
https://www.edisontd.nl/document-details/5820
https://www.edisontd.nl/document-details/3773
https://www.edisontd.nl/document-details/8908
https://www.edisontd.nl/document-details/4583
https://www.edisontd.nl/document-details/7907
https://www.edisontd.nl/document-details/5014
https://www.edisontd.nl/document-details/5013
https://www.edisontd.nl/document-details/4791

Macaristan
https://www.edisontd.nl/document-details/9034
https://www.edisontd.nl/document-details/10437
https://www.edisontd.nl/document-details/10436
https://www.edisontd.nl/document-details/10435
https://www.edisontd.nl/document-details/10208
https://www.edisontd.nl/document-details/10236
https://www.edisontd.nl/document-details/9425
https://www.edisontd.nl/document-details/9050
https://www.edisontd.nl/document-details/10276
https://www.edisontd.nl/document-details/10379
https://www.edisontd.nl/document-details/10374
https://www.edisontd.nl/document-details/9066
https://www.edisontd.nl/document-details/9045
https://www.edisontd.nl/document-details/3381
https://www.edisontd.nl/document-details/9046
https://www.edisontd.nl/document-details/5077
https://www.edisontd.nl/document-details/5590
https://www.edisontd.nl/document-details/5487
https://www.edisontd.nl/document-details/5134
https://www.edisontd.nl/document-details/5641
https://www.edisontd.nl/document-details/5136
https://www.edisontd.nl/document-details/8847
https://www.edisontd.nl/document-details/7352
https://www.edisontd.nl/document-details/4370
https://www.edisontd.nl/document-details/10201

İzlanda
https://www.edisontd.nl/document-details/8762
https://www.edisontd.nl/document-details/9823
https://www.edisontd.nl/document-details/8700
https://www.edisontd.nl/document-details/8716
https://www.edisontd.nl/document-details/8713
https://www.edisontd.nl/document-details/8714
https://www.edisontd.nl/document-details/4410
https://www.edisontd.nl/document-details/3778
https://www.edisontd.nl/document-details/5580
https://www.edisontd.nl/document-details/4138
https://www.edisontd.nl/document-details/5720
https://www.edisontd.nl/document-details/5491
https://www.edisontd.nl/document-details/5984

interpol
https://www.edisontd.nl/document-details/7406
https://www.edisontd.nl/document-details/7248
https://www.edisontd.nl/document-details/6692
https://www.edisontd.nl/document-details/6678

iran
https://www.edisontd.nl/document-details/7483
https://www.edisontd.nl/document-details/8955
https://www.edisontd.nl/document-details/4190
https://www.edisontd.nl/document-details/8957
https://www.edisontd.nl/document-details/5824
https://www.edisontd.nl/document-details/3556

Irak
https://www.edisontd.nl/document-details/9735
https://www.edisontd.nl/document-details/9525
https://www.edisontd.nl/document-details/9734
https://www.edisontd.nl/document-details/9733
https://www.edisontd.nl/document-details/5121
https://www.edisontd.nl/document-details/9588
https://www.edisontd.nl/document-details/3438
https://www.edisontd.nl/document-details/4664
https://www.edisontd.nl/document-details/5252

irlanda
https://www.edisontd.nl/document-details/10375
https://www.edisontd.nl/document-details/2920
https://www.edisontd.nl/document-details/2917
https://www.edisontd.nl/document-details/7512
https://www.edisontd.nl/document-details/7255
https://www.edisontd.nl/document-details/7254
https://www.edisontd.nl/document-details/5554
https://www.edisontd.nl/document-details/10381
https://www.edisontd.nl/document-details/7844
https://www.edisontd.nl/document-details/10511
https://www.edisontd.nl/document-details/7529
https://www.edisontd.nl/document-details/6887
https://www.edisontd.nl/document-details/7522
https://www.edisontd.nl/document-details/6633
https://www.edisontd.nl/document-details/7523
https://www.edisontd.nl/document-details/6631
https://www.edisontd.nl/document-details/7525
https://www.edisontd.nl/document-details/6632
https://www.edisontd.nl/document-details/10557
https://www.edisontd.nl/document-details/7513
https://www.edisontd.nl/document-details/6888
https://www.edisontd.nl/document-details/7511
https://www.edisontd.nl/document-details/5555
https://www.edisontd.nl/document-details/5232
https://www.edisontd.nl/document-details/10475
https://www.edisontd.nl/document-details/7530
https://www.edisontd.nl/document-details/3782
https://www.edisontd.nl/document-details/3377
https://www.edisontd.nl/document-details/7399
https://www.edisontd.nl/document-details/8318
https://www.edisontd.nl/document-details/7527

italya
https://www.edisontd.nl/document-details/6467
https://www.edisontd.nl/document-details/5566
https://www.edisontd.nl/document-details/9675
https://www.edisontd.nl/document-details/9674
https://www.edisontd.nl/document-details/9673
https://www.edisontd.nl/document-details/9681
https://www.edisontd.nl/document-details/9679
https://www.edisontd.nl/document-details/9678
https://www.edisontd.nl/document-details/9527
https://www.edisontd.nl/document-details/3360
https://www.edisontd.nl/document-details/10030
https://www.edisontd.nl/document-details/10193
https://www.edisontd.nl/document-details/10200
https://www.edisontd.nl/document-details/10164
https://www.edisontd.nl/document-details/5594
https://www.edisontd.nl/document-details/10257
https://www.edisontd.nl/document-details/4725
https://www.edisontd.nl/document-details/8530
https://www.edisontd.nl/document-details/8905
https://www.edisontd.nl/document-details/9237
https://www.edisontd.nl/document-details/9672
https://www.edisontd.nl/document-details/6467
https://www.edisontd.nl/document-details/5566

Kazakistan
https://www.edisontd.nl/document-details/6377
https://www.edisontd.nl/document-details/7184
https://www.edisontd.nl/document-details/4081
https://www.edisontd.nl/document-details/7234
https://www.edisontd.nl/document-details/8377

Kosova
https://www.edisontd.nl/document-details/7256
https://www.edisontd.nl/document-details/6907
https://www.edisontd.nl/document-details/8608
https://www.edisontd.nl/document-details/8667
https://www.edisontd.nl/document-details/6938
https://www.edisontd.nl/document-details/8669
https://www.edisontd.nl/document-details/8668
https://www.edisontd.nl/document-details/8670
https://www.edisontd.nl/document-details/6936
https://www.edisontd.nl/document-details/8609

Kırgızistan
https://www.edisontd.nl/document-details/10052
https://www.edisontd.nl/document-details/9235
https://www.edisontd.nl/document-details/9236

Letonya
https://www.edisontd.nl/document-details/9746
https://www.edisontd.nl/document-details/9408
https://www.edisontd.nl/document-details/9403
https://www.edisontd.nl/document-details/9383
https://www.edisontd.nl/document-details/9774
https://www.edisontd.nl/document-details/9775
https://www.edisontd.nl/document-details/9777
https://www.edisontd.nl/document-details/4879
https://www.edisontd.nl/document-details/4206
https://www.edisontd.nl/document-details/9779
https://www.edisontd.nl/document-details/4881
https://www.edisontd.nl/document-details/5885
https://www.edisontd.nl/document-details/8588
https://www.edisontd.nl/document-details/8741
https://www.edisontd.nl/document-details/9386
https://www.edisontd.nl/document-details/9778

Lichestain
https://www.edisontd.nl/document-details/10235
https://www.edisontd.nl/document-details/3354
https://www.edisontd.nl/document-details/10268
https://www.edisontd.nl/document-details/10313
https://www.edisontd.nl/document-details/10273
https://www.edisontd.nl/document-details/10373
https://www.edisontd.nl/document-details/4376

Litvanya
https://www.edisontd.nl/document-details/9807
https://www.edisontd.nl/document-details/8823
https://www.edisontd.nl/document-details/7963
https://www.edisontd.nl/document-details/6459
https://www.edisontd.nl/document-details/6238
https://www.edisontd.nl/document-details/9304
https://www.edisontd.nl/document-details/7564
https://www.edisontd.nl/document-details/9540
https://www.edisontd.nl/document-details/9832
https://www.edisontd.nl/document-details/9541
https://www.edisontd.nl/document-details/9507
https://www.edisontd.nl/document-details/9148
https://www.edisontd.nl/document-details/3342
https://www.edisontd.nl/document-details/3340
https://www.edisontd.nl/document-details/8519
https://www.edisontd.nl/document-details/6248
https://www.edisontd.nl/document-details/9563
https://www.edisontd.nl/document-details/9489
https://www.edisontd.nl/document-details/9564
https://www.edisontd.nl/document-details/7166
https://www.edisontd.nl/document-details/8829

Lüksemburg
https://www.edisontd.nl/document-details/10323
https://www.edisontd.nl/document-details/10115
https://www.edisontd.nl/document-details/6974
https://www.edisontd.nl/document-details/10339
https://www.edisontd.nl/document-details/10429
https://www.edisontd.nl/document-details/10440
https://www.edisontd.nl/document-details/10422
https://www.edisontd.nl/document-details/7884
https://www.edisontd.nl/document-details/3708
https://www.edisontd.nl/document-details/6713
https://www.edisontd.nl/document-details/5661
https://www.edisontd.nl/document-details/5660
https://www.edisontd.nl/document-details/5664
https://www.edisontd.nl/document-details/9137
https://www.edisontd.nl/document-details/5249
https://www.edisontd.nl/document-details/5368
https://www.edisontd.nl/document-details/5630
`;

const lines = input.split('\n');
let currentCountry = '';
const data = {};
const allIds = new Set();

for (let raw of lines) {
  let line = raw.trim();
  if (!line) continue;
  if (line.startsWith('https://')) {
    const id = line.split('/').pop().trim();
    if (currentCountry && id) {
      if (!data[currentCountry]) data[currentCountry] = [];
      if (!data[currentCountry].includes(id)) {
        data[currentCountry].push(id);
      }
      allIds.add(id);
    }
  } else {
    currentCountry = line;
  }
}

console.log('Countries count:', Object.keys(data).length);
console.log('Total unique IDs:', allIds.size);
for (const [c, ids] of Object.entries(data)) {
  console.log(`  ${c}: ${ids.length} docs`);
}

fs.writeFileSync('Scripts/batch_country_docs.json', JSON.stringify(data, null, 2));
console.log('Saved to Scripts/batch_country_docs.json');
