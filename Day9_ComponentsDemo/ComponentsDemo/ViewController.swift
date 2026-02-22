//
//  ViewController.swift
//  ComponentsDemo
//

import UIKit
/*
 In this query string in GET API swift Hindi tutorial we will learn what are query strings in API and how to implement query strings in your API code in swift programming. Query strings are used to pick specific information from the server and are part of get request. This tutorial covers URLComponets and URLQueryItem which are the best way to work with query string in swift.

 It's not mandatory that every get request will have a query string, but if they do then this swift tutorial is your complete package to know all about them and implement them in your swift API code.
 */
class ViewController: UIViewController {

    // MARK: Fields
    @IBOutlet weak var txtManufacturer: UITextField!
    @IBOutlet weak var txtColor: UITextField!

    private let smartPhoneResource: SmartPhoneResourceAccessor = SmartPhoneResourceAccessor()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    // MARK: Get Records button tapped
    @IBAction func getRecordsTapped(_ sender: Any) {

        let smartPhoneRequest = SmartPhoneRequest(color: txtColor.text, manufacturer: txtManufacturer.text)

        smartPhoneResource.getSmartPhones(request: smartPhoneRequest) { (response) in
            if(response?.data != nil && response?.data?.count != 0)
            {
                //your code here
            }else
            {
                //display error on main thread
            }
        }
    }
}

