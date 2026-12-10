//
//  LearningSource.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import Foundation

struct LearningSource: Identifiable {
    let title: String
    let url: URL

    var id: URL { url }
}

enum OfficialSources {
    static let pressure = LearningSource(
        title: "Lietuvos bankas · Kaip atpažinti sukčių pinkles?",
        url: URL(string: "https://www.lb.lt/lt/naujienos/primena-apie-pavojus-skaitmenineje-erdveje-kaip-atpazinti-sukciu-pinkles")!
    )

    static let police = LearningSource(
        title: "Lietuvos policija · Kaip išvengti sukčiavimų internete?",
        url: URL(string: "https://policija.lrv.lt/lt/naujienos/kaip-isvengti-sukciavimu-internete/")!
    )

    static let email = LearningSource(
        title: "NKSC · Socialinės inžinerijos atakų atpažinimas (PDF)",
        url: URL(string: "https://www.nksc.lt/doc/biuleteniai/Rekomendacija_9-leidinys.pdf")!
    )

    static let compromisedSender = LearningSource(
        title: "NKSC · Platinami duomenų viliojimo el. laiškai",
        url: URL(string: "https://www.nksc.lt/naujienos/platinami_duomenu_viliojimo_angl_phishing_el_laisk.html")!
    )

    static let qr = LearningSource(
        title: "NKSC · Sukčiavimo kampanija imituojant VMI žinutes",
        url: URL(string: "https://www.nksc.lt/naujienos/nksc_ispeja_tesiasi_interneto_sukciavimo_kampanija.html")!
    )

    static let payments = LearningSource(
        title: "Lietuvos bankas · Kaip atpažinti sukčius?",
        url: URL(string: "https://www.lb.lt/lt/kaip-atpazinti-sukcius")!
    )

    static let policeAdvice = LearningSource(
        title: "Lietuvos policija · Policija pataria",
        url: URL(string: "https://policija.lrv.lt/lt/policija-pataria/")!
    )

    static let approval = LearningSource(
        title: "Lietuvos bankas · Ginčas dėl sukčių atakos",
        url: URL(string: "https://www.lb.lt/lt/naujienos/gincas-del-sukciu-atakos-kas-turetu-kompensuoti-nuostolius-vartotojui")!
    )

    static let passwords = LearningSource(
        title: "NKSC · Apie slaptažodžius ir saugumo priemones (PDF)",
        url: URL(string: "https://www.nksc.lt/doc/biuleteniai/2023-03-29%20Apie%20slaptazodzius.pdf")!
    )

    static let response = LearningSource(
        title: "Lietuvos bankas · Pakliuvau sukčiams: ką daryti?",
        url: URL(string: "https://www.lb.lt/lt/pakliuvau-sukciams-ka-daryti")!
    )
}