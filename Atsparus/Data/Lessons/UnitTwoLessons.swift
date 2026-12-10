//
//  UnitTwoLessons.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


enum UnitTwoLessons {
    static let courses: [LessonCourse] = [
        LessonCourse(
            id: 5,
            title: "Saugus atsiskaitymas",
            sections: [
                receiving,
                approval,
                LessonReviewFactory.make(
                    id: 5003,
                    lessons: [receiving, approval]
                )
            ],
            reviewLessonID: 5003
        ),
        LessonCourse(
            id: 7,
            title: "Jei jau sureagavai",
            sections: [
                password,
                money,
                LessonReviewFactory.make(
                    id: 7003,
                    lessons: [password, money]
                )
            ],
            reviewLessonID: 7003
        )
    ]

    private static let receiving = LessonDefinition(
        id: 5001,
        title: "Gaunu ar siunčiu pinigus?",
        steps: [
            .information(
                title: "Gavimui nereikia kortelės paslapčių",
                text: "Parduodant prekę, pirkėjo nuoroda gali imituoti pinigų gavimą. Įskaitymui į tavo sąskaitą nereikia tavo kortelės numerio ar CVV. Mokėjimo ekrano nuotrauka nėra gautų pinigų patvirtinimas.",
                tip: "Ar pinigai iš tikrųjų gauti, tikrink savo banko programėlėje, kurią atsidarei pats."
            ),
            .question(LessonQuestion(
                prompt: "Parduodi dviratį. Paliesk prašymą, kuris netinka pinigams į tavo sąskaitą gauti.",
                answers: [
                    LessonAnswer(
                        text: "Sveiki, perku jūsų dviratį.",
                        explanation: "Susidomėjimas preke dar nepatvirtina apmokėjimo.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Pinigams gauti suveskite kortelės numerį ir CVV mano atsiųstame puslapyje.",
                        explanation: "Pervedimui į tavo sąskaitą kortelės duomenų nereikia.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Kada būtų galima atsiimti dviratį?",
                        explanation: "Atsiėmimo klausimas neprašo mokėjimo paslapčių.",
                        isCorrect: false
                    )
                ],
                style: .sms(sender: "Pirkėjas")
            )),
            .question(LessonQuestion(
                prompt: "Pirkėjas atsiunčia pavedimo nuotrauką. Tavo sąskaitoje pinigų dar nėra. Ką darai prieš atiduodamas prekę?",
                answers: [
                    LessonAnswer(
                        text: "Atiduodu, nes nuotraukoje matyti mano vardas.",
                        explanation: "Net asmeniškai pritaikytas dokumentas gali būti suklastotas.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Pasitikiu, jei nuotraukoje yra banko logotipas.",
                        explanation: "Logotipas neįrodo, kad pervedimas įvykdytas.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Laukiu ir savo banke patikrinu, ar lėšos įskaitytos.",
                        explanation: "Tikrink faktinį įskaitymą, o ne pirkėjo pateiktą vaizdą.",
                        isCorrect: true
                    )
                ],
                style: .standard
            ))
        ],
        sources: [
            OfficialSources.payments,
            OfficialSources.policeAdvice
        ]
    )

    private static let approval = LessonDefinition(
        id: 5002,
        title: "Tvirtinu tik savo veiksmą",
        steps: [
            .information(
                title: "Patvirtinimas turi pasekmes",
                text: "Netvirtink mokėjimo, kurio pats nepradėjai. Gavęs netikėtą patvirtinimo užklausą, sustok. Jei kilo įtarimas, su banku susisiek jo oficialiu kanalu.",
                tip: "Kito žmogaus paaiškinimas nepakeičia to, kokį veiksmą tavęs prašoma patvirtinti."
            ),
            .question(LessonQuestion(
                prompt: "Pinigų niekam nesiuntei. Gauni prašymą patvirtinti 480 € mokėjimą. Ką darai?",
                answers: [
                    LessonAnswer(
                        text: "Netvirtinu ir pats susisiekiu su banku oficialiu kanalu.",
                        explanation: "Tai ne tavo pradėtas mokėjimas. Jo tvirtinti negalima.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Patvirtinu, kad užklausa dingtų.",
                        explanation: "Taip gali patvirtinti patį mokėjimą.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Patvirtinu, jei skambintojas sako, kad taip mokėjimą atšauksiu.",
                        explanation: "Skambintojo paaiškinimas nepaverčia mokėjimo tvirtinimo atšaukimu.",
                        isCorrect: false
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Žmogus žada tau pervesti pinigus, bet prašo patvirtinti tavo sąskaitos mokėjimą. Koks saugus sprendimas?",
                answers: [
                    LessonAnswer(
                        text: "Patvirtinu, jei suma sutampa su žadėta įplauka.",
                        explanation: "Sutampanti suma nereiškia, kad mokėjimas skirtas pinigams gauti.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Netvirtinu mokėjimo, kurio nepradėjau.",
                        explanation: "Pažadas apie įplauką nėra pagrindas tvirtinti svetimą mokėjimą.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Pirmiausia pasakau skambintojui savo prisijungimo kodą.",
                        explanation: "Kodu nesidalyk. Tai nepatikrins užklausos saugumo.",
                        isCorrect: false
                    )
                ],
                style: .standard
            ))
        ],
        sources: [
            OfficialSources.approval,
            OfficialSources.police
        ]
    )

    private static let password = LessonDefinition(
        id: 7001,
        title: "Atskleidžiau prisijungimą",
        steps: [
            .information(
                title: "Veik iš oficialios paskyros",
                text: "Netikroje svetainėje įvedei pašto slaptažodį? Oficialioje paslaugoje jį nedelsdamas pakeisk ir įjunk dviejų veiksnių autentifikavimą. Jei tą patį slaptažodį naudojai kitur, pakeisk ir ten.",
                tip: "Jei prisijungti nebegali, naudok oficialią paslaugos teikėjo paskyros atkūrimo procedūrą."
            ),
            .question(LessonQuestion(
                prompt: "Netikrame puslapyje įvedei el. pašto slaptažodį. Prie paskyros dar gali prisijungti. Nuo ko pradedi?",
                answers: [
                    LessonAnswer(
                        text: "Tik ištrinu gautą laišką.",
                        explanation: "Laiško ištrynimas nepanaikina jau atskleisto slaptažodžio.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Laukiu, ar kas nors pasikeis.",
                        explanation: "Kol lauki, atskleistas slaptažodis lieka tinkamas prisijungti.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Oficialioje paslaugoje pakeičiu slaptažodį ir įjungiu papildomą autentifikavimą.",
                        explanation: "Nedelsk apsaugoti paskyros ir naudok oficialų paslaugos kanalą.",
                        isCorrect: true
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Atskleistą slaptažodį naudojai ir kitoje paskyroje. Ką dar reikia padaryti?",
                answers: [
                    LessonAnswer(
                        text: "Kitoje paskyroje taip pat nustatyti kitą, unikalų slaptažodį.",
                        explanation: "Pakartotinai naudotas slaptažodis kelia pavojų ir kitai paskyrai.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Nieko, nes laiškas buvo apie paštą.",
                        explanation: "Tas pats slaptažodis gali būti išbandytas ir kitose paslaugose.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Abiem paskyroms pasirinkti tą patį naują slaptažodį.",
                        explanation: "Taip vėl susietum abiejų paskyrų saugumą. Naudok skirtingus.",
                        isCorrect: false
                    )
                ],
                style: .standard
            ))
        ],
        sources: [
            OfficialSources.compromisedSender,
            OfficialSources.passwords
        ]
    )

    private static let money = LessonDefinition(
        id: 7002,
        title: "Atskleidžiau kortelę ar pervedžiau",
        steps: [
            .information(
                title: "Nedelsk kreiptis į banką",
                text: "Atskleidei kortelės duomenis ar pervedei sukčiui? Nutrauk bendravimą ir nedelsdamas kreipkis į banką oficialiu kanalu. Nutekėjusią kortelę užblokuok. Išsaugok turimą informaciją ir pranešk policijai.",
                tip: "Greita reakcija gali padėti, tačiau pinigų grąžinimas nėra garantuotas. Nemokėk papildomai už pažadą juos atgauti."
            ),
            .question(LessonQuestion(
                prompt: "Netikrame siuntos puslapyje pateikei kortelės numerį ir CVV. Koks skubus veiksmas?",
                answers: [
                    LessonAnswer(
                        text: "Laukiu pirmo nepažįstamo mokėjimo.",
                        explanation: "Nelauk nuostolio – duomenys jau atskleisti.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Blokuoju kortelę oficialioje banko programėlėje ir kreipiuosi į banką.",
                        explanation: "Taip riboji tolesnį kortelės panaudojimą ir informuoji banką.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Tik pakeičiu el. pašto slaptažodį.",
                        explanation: "Tai neužblokuoja atskleistos mokėjimo kortelės.",
                        isCorrect: false
                    )
                ],
                style: .standard
            )),
            .question(LessonQuestion(
                prompt: "Po apgaulingo pervedimo tau žada grąžinti pinigus už papildomą 30 € mokestį. Kaip elgiesi?",
                answers: [
                    LessonAnswer(
                        text: "Daugiau nemoku; kreipiuosi į banką ir policiją, pateikiu turimą informaciją.",
                        explanation: "Naujas mokestis gali tęsti apgaulę. Veik per oficialias institucijas.",
                        isCorrect: true
                    ),
                    LessonAnswer(
                        text: "Sumoku, nes mokestis mažesnis už prarastą sumą.",
                        explanation: "Mažesnė suma nepatvirtina pažado tikrumo.",
                        isCorrect: false
                    ),
                    LessonAnswer(
                        text: "Ištrinu susirašinėjimą ir pamirštu įvykį.",
                        explanation: "Susirašinėjimas ir mokėjimo duomenys gali padėti tirti įvykį.",
                        isCorrect: false
                    )
                ],
                style: .standard
            ))
        ],
        sources: [OfficialSources.response]
    )
}
