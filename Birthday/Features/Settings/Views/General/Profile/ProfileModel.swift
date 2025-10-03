//
// ProfileModel.swift
// Birthday
// Created by luckly on 2025/8/23.
//

import Foundation

struct ProfileModel: Codable {
    var name: String
    var birthdayDate : Date

    init(name:String,birthdayDate:Date){
        self.name = name
        self.birthdayDate = birthdayDate
    }

    // functions
    //修改自己的信息
    mutating func updateProfile(name: String, birthdayDate: Date) {
        self.name = name
        self.birthdayDate = birthdayDate
    }

}