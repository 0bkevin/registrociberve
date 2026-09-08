-- One-time, explicit mapping of the completed 360-record audit inventory.
-- Approved scope change: six exclusions and two pending records; all other
-- existing records retain their prior main-registry eligibility, not new verification.
-- Apply AFTER migration 0010 to the reviewed dataset. Never to the original dump.
-- Additional records, if any, remain pending. Re-running after decisions aborts.
BEGIN;
CREATE TEMP TABLE approved_registry_decisions (
	incident_id text PRIMARY KEY,
	status registry_status NOT NULL DEFAULT 'included',
	reason_code text NOT NULL DEFAULT 'registry_criteria_met',
	reason text NOT NULL DEFAULT 'Se conserva en el registro principal tras la auditoría individual completada. La inclusión no confirma todas las afirmaciones ni la atribución; se mantienen sus límites de evidencia.'
) ON COMMIT DROP;
-- Explicit IDs only: this is a migration manifest, not an automated review.
INSERT INTO approved_registry_decisions (incident_id) VALUES
	('FxsgaGcmW9GkdNHNtYNLa'), -- audit row 1
	('n33-berenice-gomez-twitter-2011-09'), -- audit row 2
	('n33-ibeyise-pacheco-twitter-2011-09'), -- audit row 3
	('n33-leonardo-padron-twitter-2011-09'), -- audit row 4
	('n33-luis-carlos-diaz-twitter-2011-09'), -- audit row 5
	('n33-nelson-bocaranda-twitter-2011-09'), -- audit row 6
	('n33-rocio-san-miguel-twitter-2011-09'), -- audit row 7
	('tCJ7XuydwX_ysN_I_Eg8c'), -- audit row 8
	('anonvz-atmb-op15o-defacement-2013-10-16'), -- audit row 9
	('anonvz-policia-vargas-op15o-defacement-2013-10-16'), -- audit row 10
	('lulzsecperu-psuv-twitter-takeover-2014-02-14'), -- audit row 11
	('tAywzFCALYrs94_kFuqHZ'), -- audit row 12
	('VbBnnVqDdj0gSjelvD4dy'), -- audit row 13
	('_Sv247H41DZLCE3n6F8l6'), -- audit row 14
	('lBwyzh4PJw43goq0TcTXq'), -- audit row 15
	('go4OXc2UOWw2XMqkFSBAZ'), -- audit row 16
	('EPrs1TEjQlRHlshc5LlRw'), -- audit row 17
	('XIIVYe8-bv87Iia6cIQgo'), -- audit row 18
	('q7O1j6KMokMLjwB3XxfFi'), -- audit row 19
	('-fswzO0QKCpF_Z6Y2QZK0'), -- audit row 20
	('kapustkiy-funvisis-estudiosydesastres-2017-01-14'), -- audit row 21
	('kapustkiy-gdc-data-breach-2017-01-14'), -- audit row 22
	('kapustkiy-sunaval-data-breach-2017-01-14'), -- audit row 23
	('RKbJ30RZbYO-8O5WqWWBV'), -- audit row 24
	('e4a8rYfSAQj2sNLYt3qey'), -- audit row 25
	('caraota-digital-cyberattack-2017-03-08'), -- audit row 26
	('accion-solidaria-webattack-2017-03-09'), -- audit row 27
	('el-pitazo-ddos-2017-03-09'), -- audit row 28
	('provea-ddos-attempt-2017-03-09'), -- audit row 29
	('correo-caroni-webattack-2017-03-10'), -- audit row 30
	('syaXlJl-MeXqCHWSKKOoI'), -- audit row 31
	('Fa_h1SB76ewehMBM1payZ'), -- audit row 32
	('2eCgRljE7emYUP6n_Jzim'), -- audit row 33
	('mud-unidadvenezuela-defacement-2017-07-29'), -- audit row 34
	('4HlvGdU617QavQC3F1knn'), -- audit row 35
	('tbguardians-antv-2017-07-31'), -- audit row 36
	('tbguardians-mppeuct-2017-07-31'), -- audit row 37
	('tbguardians-vtv-2017-07-31'), -- audit row 38
	('mud-unidadvenezuela-defacement-2017-08-06'), -- audit row 39
	('tbguardians-armada-2017-08-07'), -- audit row 40
	('tbguardians-asamblea-nacional-2017-08-07'), -- audit row 41
	('tbguardians-bancaribe-2017-08-07'), -- audit row 42
	('tbguardians-cantv-2017-08-07'), -- audit row 43
	('tbguardians-caracas-2017-08-07'), -- audit row 44
	('tbguardians-cencoex-2017-08-07'), -- audit row 45
	('tbguardians-ciara-2017-08-07'), -- audit row 46
	('tbguardians-cicpc-2017-08-07'), -- audit row 47
	('tbguardians-cne-2017-08-07'), -- audit row 48
	('tbguardians-conatel-2017-08-07'), -- audit row 49
	('tbguardians-despegar-2017-08-07'), -- audit row 50
	('tbguardians-digitel-web-2017-08-07'), -- audit row 51
	('tbguardians-directv-2017-08-07'), -- audit row 52
	('tbguardians-ejercito-2017-08-07'), -- audit row 53
	('tbguardians-farmatodo-2017-08-07'), -- audit row 54
	('tbguardians-fona-2017-08-07'), -- audit row 55
	('tbguardians-gobierno-en-linea-2017-08-07'), -- audit row 56
	('tbguardians-inces-2017-08-07'), -- audit row 57
	('tbguardians-inpsasel-2017-08-07'), -- audit row 58
	('tbguardians-intt-2017-08-07'), -- audit row 59
	('tbguardians-ivss-2017-08-07'), -- audit row 60
	('tbguardians-mercadolibre-2017-08-07'), -- audit row 61
	('tbguardians-movilnet-web-2017-08-07'), -- audit row 62
	('tbguardians-movistar-web-2017-08-07'), -- audit row 63
	('tbguardians-pnb-2017-08-07'), -- audit row 64
	('tbguardians-presidencia-2017-08-07'), -- audit row 65
	('tbguardians-saime-2017-08-07'), -- audit row 66
	('tbguardians-tsj-2017-08-07'), -- audit row 67
	('tbguardians-viceministerio-africa-2017-08-07'), -- audit row 68
	('OsFmNS2GkwW0_LCeDJBr9'), -- audit row 69
	('rOFddVEFPuIyUI6tDnmcM'), -- audit row 70
	('eBe3lGlKUH5OIODTc-3sy'), -- audit row 71
	('1nyhQy_gzYBfy8RWlH5uh'), -- audit row 72
	('8lUbKOkxV6ntHJ0XTyJEy'), -- audit row 73
	('3iTX-cLq8c0hBGHpdIRQ1'), -- audit row 74
	('pIBNukPRjrEvDna3HhDuH'), -- audit row 75
	('cMpIdctbNs0jR8dNfP_l8'), -- audit row 76
	('3P32wC-JM5wnfqAxAuFJI'), -- audit row 77
	('iVr_e58s5j5R5efJNGj9N'), -- audit row 78
	('apjDVNLwF8JrAcYON7jGY'), -- audit row 79
	('QuzKZquBrCgGtzx2rzXUJ'), -- audit row 80
	('xhQeffEyhlDdt_LmLdurp'), -- audit row 81
	('Bu5gfIv0xG6XhbXrx2OkK'), -- audit row 82
	('VJP6uzzISiTQmDVWfIijq'), -- audit row 83
	('h1xlgiXHX-rD_tmmynI_j'), -- audit row 84
	('5TNJ_DuGmxQY47w57QT0Q'), -- audit row 85
	('ldlp-sebin-db-destruction-claim-2020-03'), -- audit row 86
	('u7ljGln6-R5Ofk7VVcVJG'), -- audit row 87
	('Z979BripPzMqeFyxcivkn'), -- audit row 88
	('s7OT_fxdSGCYVNRKlOOiu'), -- audit row 89
	('ldlp-dgcim-db-destruction-claim-2020-09'), -- audit row 90
	('kntYvGJCHQ9uzqYrbLQaB'), -- audit row 91
	('vnNnWMyZEUs-2cdl6WPkO'), -- audit row 92
	('IxmdRxD8qwJv7I4PAbB34'), -- audit row 93
	('iyhuKwhkyYDNo5Zo7Yz1j'), -- audit row 94
	('5xd-GbXZCXHIOY7XjyAU0'), -- audit row 95
	('f2FjqgqffnxCQajaprD-f'), -- audit row 96
	('k8NVJo5ewtmkOzNO8yEh-'), -- audit row 97
	('vk4PihG4SEcsLET7wuBhN'), -- audit row 98
	('m4gbJkgk3rEA1rMW9tuzW'), -- audit row 99
	('UtEfx9noKIrz-w9RUZGW9'), -- audit row 100
	('iikS7zH4GPKkaboDeIr3i'), -- audit row 101
	('h-as78_M4ksA25eSk-9pk'), -- audit row 102
	('LgLyuj0rXfmED2tutNLiZ'), -- audit row 103
	('FCX7Qi7Qkl7nFghFkr96v'), -- audit row 104
	('zyDNUoQJEOExpIjuG2rSY'), -- audit row 105
	('TZLSHWHEQ5tCsjaPsO5yv'), -- audit row 106
	('Rv_JPQ7HZUVFUjgnpmGZZ'), -- audit row 107
	('28LbMQE3yABdXPc7r5qma'), -- audit row 108
	('qpev-false-copyright-restriction-2023-03-04'), -- audit row 109
	('1FsLg8H5Atweongg5j7wV'), -- audit row 110
	('okXI2zOvXk-o1qPBtdR6l'), -- audit row 111
	('H7-w_sd3CWLwpIxDYXrnv'), -- audit row 112
	('GJsVEnOBA9CbIpL6nTfIK'), -- audit row 113
	('diario-panorama-domain-impersonation-2023-05-03'), -- audit row 114
	('gA28R8GIKXbbXHuY5xZIl'), -- audit row 115
	('Hfe-CbghBy43rhmmfR1mw'), -- audit row 116
	('aporrea-ddos-2023-05-07'), -- audit row 117
	('1trkXlpreSA-tiAAfFA5u'), -- audit row 118
	('vT6v3obnUnH4c1alcyngv'), -- audit row 119
	('el-pitazo-whatsapp-phishing-2023-05-26'), -- audit row 120
	('el-nacional-whatsapp-phishing-2023-06-12'), -- audit row 121
	('rdn-whatsapp-phishing-2023-07-21'), -- audit row 122
	('vzT55FukOj3wYLicagotp'), -- audit row 123
	('cazadores-fake-news-ddos-2023-09-14'), -- audit row 124
	('la-gran-aldea-ddos-2023-11-23'), -- audit row 125
	('AB3sc5BlpziNZ5XiZm5mT'), -- audit row 126
	('ZOwEqnbK63nHE7LiUxpR8'), -- audit row 127
	('EwWcUg5YIegfIpO7gTf0p'), -- audit row 128
	('QoTNQH-qD5yafVso8todO'), -- audit row 129
	('1ouGjKkO9kM_2JneFNrs9'), -- audit row 130
	('KaUxFIx9PHUTIAWyM6l7T'), -- audit row 131
	('N7IDaXgWTh6i_gqZASVYK'), -- audit row 132
	('L86NoJj8HVnZyXKLl0E7O'), -- audit row 133
	('2bhI3LRJ6nTy07BbhPWuI'), -- audit row 134
	('A01ZZ1ybmAzWdvwCA1GjZ'), -- audit row 135
	('YvNY4Ytg7xzP5-S27OeHl'), -- audit row 136
	('LAnRXIoRdrXP4aAWAreyh'), -- audit row 137
	('O740EjEPPUgOUv0LihwoI'), -- audit row 138
	('-xJr6GFj08-gSOkfw7Obk'), -- audit row 139
	('zI5xgWyHPz3Mk4IuJND7X'), -- audit row 140
	('0kku5JSXz6cQz0XuoRoAD'), -- audit row 141
	('3JnpV19wMCxKSjcw4DnaP'), -- audit row 142
	('6fGx1zfSylVhFQbf8ODGM'), -- audit row 143
	('IbISe63LmwqifGSslOdws'), -- audit row 144
	('bmSXVuWY5VBnF6U9yJtf-'), -- audit row 145
	('iokDDdcnSNeqTLe9VmXjx'), -- audit row 146
	('pQcmzVHdaOhBiJ1COLl7h'), -- audit row 147
	('HnIzthKUDRFGqHVgqWILO'), -- audit row 148
	('ZERY3QpFnFaM1xKZ0gt0x'), -- audit row 149
	('iDKUp2AqJZ74hN_hRyyTQ'), -- audit row 150
	('laFbAljfAswiIYmvspnoK'), -- audit row 151
	('rQcv0TIwPnLhQtSvBLPaq'), -- audit row 152
	('v42LSGfpbVEBlqV9138Mb'), -- audit row 153
	('ztT5VUv3wIZMP1LfBXDkV'), -- audit row 154
	('F6z03694W4m6BfsCNY8Yf'), -- audit row 155
	('Fa9VLCaHV-Kxy55gRytle'), -- audit row 156
	('K5lIn4nmB07XeeUzyCi7S'), -- audit row 157
	('_a-UuLUjQohAGu5eJZQOv'), -- audit row 158
	('ouYF7Tgq8eNV7ELw2xNY7'), -- audit row 159
	('z1UOTv9AWk0dA6BlG_-sY'), -- audit row 160
	('FotKs7RhWfrYbMcY_xkMG'), -- audit row 161
	('IV20FXUkmhOG8ktTpCCmv'), -- audit row 162
	('TOOkbj2cZAwK894SMniaH'), -- audit row 163
	('a-jJuKjCJaR8D8DXeV6ON'), -- audit row 164
	('MrCwXMMNRaaUBHlX8KWno'), -- audit row 165
	('Q7uresNMeJZxrUY5Re6gR'), -- audit row 166
	('QytqLv_c8jB6pY3EyC7by'), -- audit row 167
	('iwmOJ4dBg47DdpZUUZz4K'), -- audit row 168
	('teamhdp-bancamiga-account-data-claim-2024-08-04'), -- audit row 169
	('teamhdp-tsj-access-claim-2024-08-04'), -- audit row 170
	('38mBgBtIPdLiMlBsVbFBR'), -- audit row 171
	('F1hvIk3Wg50zmMramqEme'), -- audit row 172
	('FVzEWCx27cBJNMSVK3h21'), -- audit row 173
	('OQahJKIpNQu2ZtNlc2LY5'), -- audit row 174
	('WCT-x5R_FL84_8GuGwqF_'), -- audit row 175
	('rmgcCKxmUpw_legsLYCb9'), -- audit row 176
	('jij-WkePpLZNm6fcbuDmE'), -- audit row 177
	('I6-rrPUvtiMBpKpzf8IUp'), -- audit row 178
	('QiWTnt3SIbbREle1aoa5r'), -- audit row 179
	('auiyx7h1shYu4_2vVqrYG'), -- audit row 180
	('qkl4sB9dwLXkDRlrWlHfg'), -- audit row 181
	('S0g7rEt8ONiUsG1p7zbUn'), -- audit row 182
	('-k2Fh_FSvb55wDs3ndX5O'), -- audit row 183
	('Qnj6u3vQ3OjZQuMJ_pcsd'), -- audit row 184
	('TVU6TIOtdikqIEgDOSz9_'), -- audit row 185
	('WZYm6RNXHoKdCgg3r-V9r'), -- audit row 186
	('ZsERpd3VKAHBNI88y0VC5'), -- audit row 187
	('_ydtE4S4mOxAvZjoUaqrm'), -- audit row 188
	('cTc8wvbkLsG_FDGy5Rb6W'), -- audit row 189
	('gnN0kBdyfjg6P13qhskqI'), -- audit row 190
	('hAsK2KN8_jZWSVyXbT7bv'), -- audit row 191
	('jzaglp8RASnBbnh6Cgydp'), -- audit row 192
	('-ub4ZgOgjFNhM4rcTwNmS'), -- audit row 193
	('-zL0pKRok8SlnFkptbC-b'), -- audit row 194
	('4XKtXAr3gHUFGizbrZLXs'), -- audit row 195
	('Nu_y5Vb7UuC8pJM4cDnCe'), -- audit row 196
	('Sugs0S-Q1gVLJoEtpjfEe'), -- audit row 197
	('W_gWAMWabOfv-7BwPFR0b'), -- audit row 198
	('kH91YDjCyblj_StzsLj3b'), -- audit row 199
	('rjZaBwk1sNtvHcP8tVOnj'), -- audit row 200
	('NPFXT8BQ0WR3DUuM1OCRE'), -- audit row 201
	('CcSOrlgfwmiLScnEm9Fg8'), -- audit row 202
	('LJetAACb3KZJYjG8EnCsG'), -- audit row 203
	('QwSu217YhKyZ1zsGiEx9k'), -- audit row 204
	('VByz7ekOn7CLSRN3UAkeO'), -- audit row 205
	('gLxDR5Lzp9LNGeVF1u9rx'), -- audit row 206
	('aygrHrU0JLPmwCje8YHt9'), -- audit row 207
	('lEYcKC9qiUkcrX7Fg-uky'), -- audit row 208
	('9ASyjgkTVnfbc4jpnSn2f'), -- audit row 209
	('AMN_9Kh_Cdq_iNnJFM9Ww'), -- audit row 210
	('R3HWcvv3MTLJ9jJkTagiF'), -- audit row 211
	('myZNaYd_6UdR73jF7T73K'), -- audit row 212
	('-4-TxxGJejKYA34DiKXSu'), -- audit row 213
	('5Ep37g35MsaL7DZvaKYZr'), -- audit row 214
	('7jYdB8McRD6ph_fz_jilY'), -- audit row 215
	('ItKOkD4lOVEbH6puUooMj'), -- audit row 216
	('VNvbd-yqaglj6w9jKrcrN'), -- audit row 217
	('YSgFEhfY81-uC4lXb1QyO'), -- audit row 218
	('YkOLVXE64yOarrtO_HMfE'), -- audit row 219
	('-bLXoTByx_gaHGBqBLvL-'), -- audit row 220
	('9OtgrDQnDGzYjLhDpNVZN'), -- audit row 221
	('IUeoBfj5zimDjHx88totF'), -- audit row 222
	('KNAmlMPZuHYksRZgotsCg'), -- audit row 223
	('eDQ0jmgiW87yQIRqXqeRx'), -- audit row 224
	('h5WDJHHBBnm67pkYOUoEW'), -- audit row 225
	('l9deo1Sf7m8ljyQ4EThxy'), -- audit row 226
	('GnyVTR6fkOJCKE2zgnFtE'), -- audit row 227
	('IVfFcoFxxwxCkZ9zYcpSj'), -- audit row 228
	('uiFaHtrkgPxXBq-hKf0Cf'), -- audit row 229
	('yc5pXXP_fzHUz_L-gWMoZ'), -- audit row 230
	('559BhbLZt_nMSVYGLDlMs'), -- audit row 231
	('3v6KbObMmFodn3p-T9gK8'), -- audit row 232
	('SSOMAOUgeC106qCQdb8oU'), -- audit row 233
	('KMOTtP5b7zIPSWQwOa2uP'), -- audit row 234
	('ndyqDVosKyKbue15tMLH5'), -- audit row 235
	('8rjZaXN-JdXtSEG_Kd5jp'), -- audit row 236
	('0tlBPLgtSrY4b5oMNZAqK'), -- audit row 237
	('iiwunlOOwoRd-OiN89pXM'), -- audit row 238
	('GmGA6k4ecCgd-iqERNEr6'), -- audit row 239
	('x6g47Hnsww7c61Fvzux1L'), -- audit row 240
	('yDe8rVkO47Pc8XPtqUHk5'), -- audit row 241
	('sgf5Vxt1KYeSkhSxSgcue'), -- audit row 242
	('Rcx-WXjotD5VOXd0y6Lxz'), -- audit row 243
	('yC9mE1ejGFUg0IC43kjrQ'), -- audit row 244
	('ok0hkugef_sg0tJv6QCs0'), -- audit row 245
	('qTsNEjBgSvQruOcZPuepR'), -- audit row 246
	('wxNW_F-CnDGVwIoTMux9c'), -- audit row 247
	('T9lpRuxr4raFg57LPuaoA'), -- audit row 248
	('zQ-WNupgcJNafnEQ5mj8X'), -- audit row 249
	('bpA4xfL2qhFtWkbVUD4Wh'), -- audit row 250
	('jAN7GShavOfRnOERLhoe4'), -- audit row 251
	('7yMwfsCCQqnhIiKY5JvdB'), -- audit row 252
	('xOkfzaH2hlJhkrEkMEFh0'), -- audit row 253
	('AdGPxFaW1lzp3ODk2XZFQ'), -- audit row 254
	('W0C0xpPx9zGgWKjdL7i0G'), -- audit row 255
	('bI76alojvvyLk_tcPhHe_'), -- audit row 256
	('wcAQHylD5wbWVfmaup-69'), -- audit row 257
	('KddkP6mISkqkJQgIZhvs3'), -- audit row 258
	('pcsfoOIJN7m2d4mOfQzfZ'), -- audit row 259
	('7kusJF8Bj2OB79vQzvp0C'), -- audit row 260
	('zFDq1lOrlksdsQv29iOEt'), -- audit row 261
	('Ux61fXwe7BKhOyV819E4g'), -- audit row 262
	('YAgw_eo4-h0swB4zTV7no'), -- audit row 263
	('8pTQQTWU42StNDDDoTFqd'), -- audit row 264
	('rPyrjUP4sQsDUrxICc576'), -- audit row 265
	('hmCHt9azYwsS4glqtZiNw'), -- audit row 266
	('bGTC2o7fJirGLxWk_LbO4'), -- audit row 267
	('Y30st5avYxNuYezJU1Xs-'), -- audit row 268
	('aNllpBe1_T6ztaV7wCyzg'), -- audit row 269
	('jnoyQLY6hhp1iaMNxdgby'), -- audit row 270
	('eK5BJtAAjsb4kUVuZREJP'), -- audit row 271
	('560eMcWQgGkFvLRncyAXL'), -- audit row 272
	('4DQGugr_eqxpE6RfHOe7o'), -- audit row 273
	('DyWzqbdc8diOkObs8RI_z'), -- audit row 274
	('W1NaT2JPiU9DW5LfA4FpZ'), -- audit row 275
	('ytYUi4iVfC_IynX2CYZoq'), -- audit row 276
	('GMfAVkM-T9cyrjGY_Sf4T'), -- audit row 277
	('zunfxYaPfhkTDjMHTM_3f'), -- audit row 278
	('cbICNMuWzPEeKup0ZPSvQ'), -- audit row 279
	('I-KVwzXK4SmYdBqfSYMhj'), -- audit row 280
	('92TxZfxke6BpxkvSSCdnU'), -- audit row 281
	('bM7j28catjesPY-EESLxi'), -- audit row 282
	('FRlHWHDvBLzUZAaLbA3sY'), -- audit row 283
	('h_NN8qpojaznBv2BaSF-Q'), -- audit row 284
	('BQ5j35c4hnNSKMOyYWFQU'), -- audit row 285
	('cl0oyIFIaFHFDvRUDZ3Hr'), -- audit row 286
	('mnCvSu9BwIRwg9pLNi2io'), -- audit row 287
	('X6OzPo3gmSFVO9vjcVjrQ'), -- audit row 288
	('5mbobIucocoJPCmJpQyus'), -- audit row 289
	('Tuq7B_DKqCAhKiVneMBFd'), -- audit row 290
	('jfLw0wzIKIkOI8K-75zz4'), -- audit row 291
	('Dk8gkWRnjcpCqNnuRGQ7d'), -- audit row 292
	('esZJ-HeGTrF-4CoKzRqjS'), -- audit row 293
	('I6lWDrc43DlisHCs75Nvd'), -- audit row 294
	('NhPBnh7eLqkha_YNxgh1j'), -- audit row 295
	('6OU7kNt2-w73Di7TIs9li'), -- audit row 296
	('Sn0Bjgf3qBb0yHMdJUQSi'), -- audit row 297
	('3sqsQ-94sXGTy_n3wg0Vh'), -- audit row 298
	('ej9E2UltcECjRGdlqq_mW'), -- audit row 299
	('XkeMKxe-WacUJAUTbJGry'), -- audit row 300
	('3UxDQPLI0ZjHhmId6QvN6'), -- audit row 301
	('bNj0BhOusDCN5Ju0lkGDc'), -- audit row 302
	('G1GVPdn0UIpFp3QyHuWVw'), -- audit row 303
	('nx4NOkggZBo1YjurOQKWj'), -- audit row 304
	('91NlaY9zG5I1e1Hnjleqm'), -- audit row 305
	('Gl-XwlbP22xVEbQyv4m8i'), -- audit row 306
	('xhCPSqAGEU7BS7q4GTMxp'), -- audit row 307
	('DOJMpHJAaWTYPLruuY-jg'), -- audit row 308
	('Dj2983SV_VggJW0pMwmnR'), -- audit row 309
	('UacgPE1qSXFFVjeMZhRG0'), -- audit row 310
	('rZcWQDlO4Uw_m-0Lfb39-'), -- audit row 311
	('mBbxRG7QfiiMi5_7OY6UD'), -- audit row 312
	('zkrb6VuxAWwoUb9IMsUYg'), -- audit row 313
	('Z0HiCp8XQUAwE2ppKVhLQ'), -- audit row 314
	('rtCGQ9FrPXuD-ZK0-OJkF'), -- audit row 315
	('-9k73TT5P0vWbzEre0PY-'), -- audit row 316
	('s-PhzpICS_APwyswtsr5w'), -- audit row 317
	('iG5c-PpJ63AE7o-JqR5e1'), -- audit row 318
	('c-pMalXMyanDpySaZtJXj'), -- audit row 319
	('6T_CEZzPTyxVobEqPg5kS'), -- audit row 320
	('ZIJpwH6ybmc9xcCj7aE3s'), -- audit row 321
	('RtWkIdDOBivtUrZ-bt8g9'), -- audit row 322
	('navzYsYJHxV_TTY4S-w4H'), -- audit row 323
	('4nlch1dTjv2LHI_Pb_srO'), -- audit row 324
	('VXbVQQ0ZLMSuH-O4VfyAl'), -- audit row 325
	('IrP50tiPyqlt8YMmHyZoh'), -- audit row 326
	('L5V1o_pVhQ9HJAgiZQbJp'), -- audit row 327
	('W-il9FSVwlPWd8kJoAUUm'), -- audit row 328
	('U6WPMk6VEh1tRm8iDLgiE'), -- audit row 329
	('fHn-CfDb6wWFj3ftxdkNJ'), -- audit row 330
	('5A9TrA9Q92xro0IHpIgrH'), -- audit row 331
	('0c_9p24sq6-JtiM-Rxjqz'), -- audit row 332
	('Yb_FnBUQT8m13YftC7m1L'), -- audit row 333
	('MI2toi6FSKEMLPkCb8NE7'), -- audit row 334
	('y3gqgb0mfajM5DddGQAF4'), -- audit row 335
	('46IsQOWu3K4CIxB9dTSwC'), -- audit row 336
	('kqvO4WH3hsXzWVg3Pf32L'), -- audit row 337
	('sHT52nWrOjrrm_Y6wGYHT'), -- audit row 338
	('xI-WLDZtAkOK6KaI8NQG7'), -- audit row 339
	('p5tNkLSwcRYS-w5hhzwqy'), -- audit row 340
	('W4lrlzhOG90zuhbxGMPr5'), -- audit row 341
	('l4lRNuFi3Yqdq3Fpp9Gpb'), -- audit row 342
	('8_1kCyIXV34fmssOe8chK'), -- audit row 343
	('UpCW6dKPxgo5ReCZa_sNa'), -- audit row 344
	('VlEwvjCBWzWWVaXuVCKP2'), -- audit row 345
	('cn6r31fd9pAfncxYnCb30'), -- audit row 346
	('0C95VXPGeZUF9-KR3umCV'), -- audit row 347
	('Wsjt1BbW2PvA7Ck3Ue65K'), -- audit row 348
	('mSbWQM0bLBm_nDhFKDGFT'), -- audit row 349
	('tu67M26YKuaan8PUYVc5t'), -- audit row 350
	('8c78HnmxiRUBx5-hUevvP'), -- audit row 351
	('YG6r6aiURg85ffqxLrVbe'), -- audit row 352
	('mining-ministry-l4tamfuck3r-2026-06-21'), -- audit row 353
	('mppsp-l4tamfuck3r-2026-06-22'), -- audit row 354
	('siverc-malconguerra2-2026-06-22'), -- audit row 355
	('banavih-dataset-sale-2026-06-23'), -- audit row 356
	('inces-j1nx5-data-sale-2026-06-24'), -- audit row 357
	('tax-stamp-malconguerra2-2026-07-03'), -- audit row 358
	('portuguesa-al-dia-ddos-2023-ipys'), -- audit row 359
	('sandy-aveledo-ddos-2023-ipys'); -- audit row 360

UPDATE approved_registry_decisions d
SET status = v.status::registry_status, reason_code = v.reason_code, reason = v.reason
FROM (VALUES
	('ZOwEqnbK63nHE7LiUxpR8', 'excluded', 'debunked_claim', 'Las capturas corresponden a una interfaz Odoo de gestión de campaña, no a evidencia de una brecha del CNE o Smartmatic. Se conserva como reclamo desmentido.'),
	('TOOkbj2cZAwK894SMniaH', 'excluded', 'technical_failure', 'La falla de la señal TDA está documentada, pero no su relación con un ataque. Televen afirmó que su sitio web funcionaba normalmente.'),
	('S0g7rEt8ONiUsG1p7zbUn', 'excluded', 'no_incident_described', 'La publicación sobre la «concesión digital» de TVES y sus capturas de YouTube no describen ni establecen un incidente cibernético.'),
	('IUeoBfj5zimDjHx88totF', 'excluded', 'maintenance_notice', 'El post muestra un aviso de mantenimiento de NIC.ve, sin reclamo explícito de ataque ni evidencia independiente de un incidente de seguridad.'),
	('GnyVTR6fkOJCKE2zgnFtE', 'excluded', 'no_incident_described', 'El post sólo menciona el dominio de SAREN y etiquetas de campaña. No describe un ataque ni aporta evidencia del estado del objetivo.'),
	('KMOTtP5b7zIPSWQwOa2uP', 'pending_verification', 'insufficient_evidence', 'La captura de un error HTTP 500 en Globovisión no establece un ataque ni una conexión con un incidente de seguridad. Se requiere evidencia adicional.'),
	('8pTQQTWU42StNDDDoTFqd', 'pending_verification', 'insufficient_evidence', 'El título del foro menciona un acceso administrativo de IPASME, pero no hay credenciales visibles, prueba de acceso ni descripción verificable del incidente.'),
	('esZJ-HeGTrF-4CoKzRqjS', 'excluded', 'outside_scope', 'Se documentan daños físicos y cortes eléctricos localizados. El componente cibernético no está establecido; se conserva como contexto fuera del registro principal.')
) v(incident_id, status, reason_code, reason) WHERE d.incident_id = v.incident_id;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents i JOIN approved_registry_decisions d ON d.incident_id = i.id) <> 360 THEN
		RAISE EXCEPTION 'Expected all 360 explicitly reviewed incident IDs; restore/reconcile the reviewed dataset first';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources s JOIN approved_registry_decisions d ON d.incident_id = s.incident_id) <> 1411 THEN
		RAISE EXCEPTION 'Expected 1411 sources from the completed reviewed dataset, not the original production dump';
	END IF;
	IF EXISTS (SELECT 1 FROM incidents i JOIN approved_registry_decisions d ON d.incident_id = i.id
		WHERE i.registry_status <> 'pending_verification' OR i.registry_reason_code <> 'awaiting_review'
		OR i.registry_decided_at IS NOT NULL OR i.registry_decided_by IS NOT NULL) THEN
		RAISE EXCEPTION 'Existing registry decisions found; do not overwrite later editorial decisions';
	END IF;
END $$;

UPDATE incidents i SET
	registry_status = d.status,
	registry_reason_code = d.reason_code,
	registry_reason = d.reason,
	registry_decided_at = transaction_timestamp(),
	registry_decided_by = 'User-approved registry scope decision, 2026-09-07; implemented by root',
	updated_at = transaction_timestamp()
FROM approved_registry_decisions d WHERE d.incident_id = i.id;

-- Local, reviewed English translations of the eight new explanations.
-- Preserve all pre-existing translations; no external translation API is used.
INSERT INTO record_translations (
	id, record_type, record_id, field_name, source_locale, target_locale,
	source_hash, source_text, translated_text, provider
)
SELECT 'registry-decision-reason-' || i.id, 'incident', i.id, 'registry_reason', 'es', 'en',
	encode(sha256(convert_to(i.registry_reason, 'UTF8')), 'hex'), i.registry_reason,
	t.translation, 'editorial'
FROM incidents i JOIN (VALUES
	('ZOwEqnbK63nHE7LiUxpR8', 'The screenshots show an Odoo campaign-management interface, not evidence of a CNE or Smartmatic breach. The record is preserved as a debunked claim.'),
	('TOOkbj2cZAwK894SMniaH', 'The TDA signal fault is documented, but no connection to an attack is established. Televen stated that its website was operating normally.'),
	('S0g7rEt8ONiUsG1p7zbUn', 'The post about TVES''s digital concession and its YouTube screenshots do not describe or establish a cyber incident.'),
	('IUeoBfj5zimDjHx88totF', 'The post shows a NIC.ve maintenance notice, without an explicit attack claim or independent evidence of a security incident.'),
	('GnyVTR6fkOJCKE2zgnFtE', 'The post only mentions SAREN''s domain and campaign hashtags. It describes no attack and provides no evidence of the target''s condition.'),
	('KMOTtP5b7zIPSWQwOa2uP', 'The screenshot of an HTTP 500 error on Globovisión does not establish an attack or a connection to a security incident. Additional evidence is required.'),
	('8pTQQTWU42StNDDDoTFqd', 'The forum title mentions IPASME administrative access, but no credentials, access demonstration, or verifiable incident description are visible.'),
	('esZJ-HeGTrF-4CoKzRqjS', 'Physical damage and localized electricity cuts are documented. A cyber component is not established; the record is preserved as context outside the main registry.')
) t(incident_id, translation) ON t.incident_id = i.id;
COMMIT;
