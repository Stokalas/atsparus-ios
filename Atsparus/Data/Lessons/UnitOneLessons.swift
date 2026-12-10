//
//  UnitOneLessons.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


enum UnitOneLessons {
    static let courses: [LessonCourse] = [
        LessonCourse(
            id: 1,
            title: "Sustok prieš reaguodamas",
            sections: [
                pressure,
                secrets,
                LessonReviewFactory.make(
                    id: 1003,
                    lessons: [pressure, secrets]
                )
            ],
            reviewLessonID: 1003
        ),
        LessonCourse(
            id: 3,
            title: "Patikrink pranešimą",
            sections: [
                sender,
                links,
                LessonReviewFactory.make(
                    id: 3003,
                    lessons: [sender, links]
                )
            ],
            reviewLessonID: 3003
        )
    ]

    private static let pressure = LessonDefinition(
        id: 1001,
        title: "Skubinimas ir grasinimai",
        steps: [
            .information(
                title: "Skuba trukdo patikrinti",
                text: "Sukčiai gali gąsdinti sąskaitos užblokavimu ar reikalauti veikti tuoj pat. Skubinimas yra perspėjimas sustoti ir patikrinti prašymą.",
                tip: "Prieš veikdamas, informaciją patikrink savarankiškai atidarytoje oficialioje programėlėje ar svetainėje."
            ),
            .question(LessonQuestion(
                prompt: "Paliesk sakinį, kuriuo bandoma sukelti skubą.",
                answers: [
                    LessonAnswer(
                        text: "Pranešimas apie jūsų paskyrą.",
                        explanation: "Čia tik pristatoma pranešimo tema.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Per 10 minučių patvirtinkite duomenis, kitaip paskyra bus užblokuota.",
                        explanation: "Trumpas terminas ir grasinimas skatina veikti nepatikrinus.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Klientų aptarnavimo skyrius.",
                        explanation: "Tai parašas. Ieškok laiko spaudimo.",
                        isCorrect: false
                    )
                ],
                style: .sms(sender: "Paskyros centras")
            )),
            .question(LessonQuestion(
                prompt: "Lauki siuntos. Žinutė reikalauja per 10 minučių atnaujinti duomenis. Ką darai?",
                answers: [
                    LessonAnswer(
                        text: "Skubu vykdyti, nes tikrai laukiu siuntos.",
                        explanation: "Tikra aplinkybė dar nepatvirtina žinutės tikrumo.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Atsakau ir prašau pratęsti terminą.",
                        explanation: "Atsakymas tam pačiam siuntėjui nėra nepriklausomas patikrinimas.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Siuntos būseną tikrinu oficialioje vežėjo programėlėje.",
                        explanation: "Informaciją tikrini atskirai nuo gauto pranešimo.",
                        isCorrect: true
                    )
                ],
                style: .standard
            ))
        ],
        sources: [OfficialSources.pressure]
    )

    private static let secrets = LessonDefinition(
        id: 1002,
        title: "Ko iš tavęs prašoma?",
        steps: [
            .information(
                title: "Prisijungimo duomenys – tik tau",
                text: "Banku apsimetantis žmogus gali prašyti slaptažodžio, PIN ar vienkartinio kodo. Šių duomenų neatskleisk žinute, laišku ar telefonu.",
                tip: "Oficialiai atrodantis vardas ar parašas nesuteikia teisės prašyti tavo prisijungimo paslapčių."
            ),
            .question(LessonQuestion(
                prompt: "Paliesk prašymą atskleisti prisijungimo paslaptį.",
                answers: [
                    LessonAnswer(
                        text: "Sveiki, kreipiamės dėl paskyros saugumo.",
                        explanation: "Pasisveikinimas neatskleidžia, ko prašoma.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Atsiųskite savo banko prisijungimo slaptažodį atsakydami į šį laišką.",
                        explanation: "Slaptažodžio niekam nesiųsk, net prisistatančiam banko darbuotoju.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Pagarbiai, pagalbos komanda.",
                        explanation: "Parašą galima nukopijuoti. Ieškok prašymo pateikti duomenis.",
                        isCorrect: false
                    )
                ],
                style: .email(
                    sender: "Paskyrų pagalba <pagalba@paskyros-patvirtinimas.lt>",
                    subject: "Paskyros saugumas"
                )
            )),
            .question(LessonQuestion(
                prompt: "Skambintojas prisistato banko darbuotoju ir prašo pasakyti vienkartinį prisijungimo kodą. Kaip elgiesi?",
                answers: [
                    LessonAnswer(
                        text: "Kodo nesakau ir pats susisiekiu oficialiu banko numeriu.",
                        explanation: "Paslapties neatskleidi, o skambintojo teiginį patikrini atskirai.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Pasakau, jei jis žino mano vardą.",
                        explanation: "Žinomas vardas nepatvirtina skambintojo tapatybės.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Pasakau, nes kodas galioja trumpai.",
                        explanation: "Trumpas galiojimas nereiškia, kad kodu saugu dalytis.",
                        isCorrect: false
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Pažymėk visas žinutės dalis, kuriose matai įspėjamųjų ženklų.",
                answers: [
                    LessonAnswer(
                        text: "Pranešimas apie jūsų paskyrą.",
                        explanation: "Tai neutrali pranešimo tema.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Jei per 10 minučių neatsakysite, paskyra bus užblokuota.",
                        explanation: "Trumpas terminas ir grasinimas skatina veikti nepatikrinus.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Atsakydami atsiųskite vienkartinį prisijungimo kodą.",
                        explanation: "Prašymas atskleisti prisijungimo kodą yra įspėjamasis ženklas.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Pagarbiai, pagalbos komanda.",
                        explanation: "Tai parašas. Jis pats nepatvirtina, kas siuntė žinutę.",
                        isCorrect: false
                    )
                ],
                style: .sms(sender: "Paskyrų pagalba"),
                selectsAllWarningSigns: true
            ))
        ],
        sources: [OfficialSources.police]
    )

    private static let sender = LessonDefinition(
        id: 3001,
        title: "Siuntėjas nėra garantija",
        steps: [
            .information(
                title: "Vardas ir adresas – skirtingi dalykai",
                text: "Rodomą siuntėjo vardą lengva nukopijuoti. Patikrink visą el. pašto adresą. Net pažįstamo žmogaus paskyra gali būti užvaldyta.",
                tip: "Netikėtą prašymą patikrink kitu, jau žinomu ryšio kanalu. Vien siuntėjo atpažinimo nepakanka."
            ),
            .question(LessonQuestion(
                prompt: "Mokomasis pavyzdys: tikras įmonės domenas yra siunta.lt. Kuris siuntėjo adresas naudoja KITĄ domeną?",
                answers: [
                    LessonAnswer(
                        text: "pagalba@siunta.lt",
                        explanation: "Domenas sutampa, bet vien tai laiško saugumo negarantuoja.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "info@siunta.lt",
                        explanation: "Tai tas pats domenas, tik kita pašto dėžutė.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "pagalba@siunta-pagalba.lt",
                        explanation: "Po @ parašytas kitas domenas. Panašumas nėra sutapimas.",
                        isCorrect: true
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Draugas atsiuntė netikėtą nuorodą, kur prašoma prisijungti prie pašto. Ką darai?",
                answers: [
                    LessonAnswer(
                        text: "Prisijungiu, nes siuntėjas pažįstamas.",
                        explanation: "Pažįstama paskyra taip pat gali būti užvaldyta.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Paskambinu draugui anksčiau turėtu numeriu ir patikrinu prašymą.",
                        explanation: "Kitas ryšio kanalas padeda patikrinti netikėtą prašymą.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Prisijungiu, jei laiške nėra rašybos klaidų.",
                        explanation: "Taisyklinga kalba nepatvirtina prašymo saugumo.",
                        isCorrect: false
                    )
                ],
                style: .standard
            ))
        ],
        sources: [
            OfficialSources.email,
            OfficialSources.compromisedSender
        ]
    )

    private static let links = LessonDefinition(
        id: 3002,
        title: "Nuorodos ir QR kodai",
        steps: [
            .information(
                title: "QR kodas taip pat gali būti nuoroda",
                text: "QR kodas savaime nepatvirtina svetainės tikrumo. Sukčiai juo gali nukreipti į netikrą prisijungimo puslapį. Nuorodos užrašas taip pat gali slėpti kitą adresą.",
                tip: "Gavęs netikėtą pranešimą, paskyrą atsidaryk pats per oficialią svetainę ar programėlę."
            ),
            .question(LessonQuestion(
                prompt: "Laiškas žada mokesčių grąžinimą ir kviečia prisijungti nuskaičius QR kodą. Kaip patikrinsi informaciją?",
                answers: [
                    LessonAnswer(
                        text: "Pats atsidarysiu oficialią VMI svetainę ir savo paskyrą.",
                        explanation: "Tikrink per oficialią svetainę, nepriklausomai nuo laiško nuorodos.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Prisijungsiu per QR kodą, jei puslapyje bus VMI logotipas.",
                        explanation: "Logotipą galima nukopijuoti į netikrą puslapį.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Pasitikėsiu, nes QR kodai saugesni už nuorodas.",
                        explanation: "QR kodas gali nukreipti į tokią pačią sukčiavimo svetainę.",
                        isCorrect: false
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Paliesk dalį, kuria siūloma prisijungti per QR kodą.",
                answers: [
                    LessonAnswer(
                        text: "Pranešimas apie deklaraciją.",
                        explanation: "Tai laiško tema, o ne prisijungimo būdas.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Parengta jūsų deklaracijos informacija.",
                        explanation: "Šis sakinys dar nenurodo, kaip prisijungti.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Norėdami prisijungti, nuskaitykite pridėtą QR kodą.",
                        explanation: "Šį kelią praleisk: paskyrą atsidaryk oficialioje svetainėje pats.",
                        isCorrect: true
                    )
                ],
                style: .email(
                    sender: "Deklaracijų skyrius <deklaracijos@deklaravimo-pagalba.lt>",
                    subject: "Informacija apie deklaraciją"
                )
            ))
        ],
        sources: [
            OfficialSources.qr,
            OfficialSources.email
        ]
    )
}
