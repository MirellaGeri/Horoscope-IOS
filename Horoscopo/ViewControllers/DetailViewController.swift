//
//  DetailViewController.swift
//  Horoscopo
//
//  Created by Turno Mananas on 19/11/2026.
//

import UIKit

class DetailViewController: UIViewController {
    // MARK: - Declaraciones
    var horoscope : Horoscope!
    var isFavorite = false
    // MARK: - Outlets
    @IBOutlet weak var favoriteMenuItem: UIBarButtonItem!
    @IBOutlet weak var signImageView: UIImageView!
    @IBOutlet weak var nameHoroscopeLabel: UILabel!
    @IBOutlet weak var datesHoroscopeLabel: UILabel!
    @IBOutlet weak var shadowImageView: UIImageView!
    @IBOutlet weak var predictionTextView: UITextView!
    
    // MARK: - lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        navigationItem.title = horoscope.name
        navigationItem.subtitle = horoscope.dates
        predictionTextView.layer.cornerRadius = 15
        signImageView.image = horoscope.sign
        shadowImageView.image = horoscope.sign
        nameHoroscopeLabel.text = horoscope.name
        datesHoroscopeLabel.text = horoscope.dates
    
        isFavorite = SessionManager().isFavorite(id: horoscope.id)
        setFavoriteIcon()
        Task{
            await getHoroscopePrediction()
        }
    }
    // MARK: - Buttons
    @IBAction func favoriteMenuClicked(_ sender: Any) {
        let session =  SessionManager()
        if(isFavorite){
            session.setFavorite(id: "")
        }else{
            session.setFavorite(id: horoscope.id)
        }
        isFavorite = !isFavorite
        setFavoriteIcon()
    }
    @IBAction func buttonNavigationCalendar(_ sender: UISegmentedControl) {
        let period : String
        switch sender.selectedSegmentIndex{
        case 0: period = "daily"
        case 1: period = "weekly"
        case 2: period = "monthly"
        default: period = "daily"
        }
        Task{
            await getHoroscopePrediction(period: period)
        }
    }
    
    @IBAction func shareMenuClicked(_ sender: Any) {
        let text = "This is your horoscope"
        let textToShare = [text]
        let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
        
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    // MARK: - Funciones
    func setFavoriteIcon(){
        if isFavorite{
            favoriteMenuItem.image = UIImage(systemName: "heart.fill")
        }else{
            favoriteMenuItem.image = UIImage(systemName: "heart")
        }
    }
    func getHoroscopePrediction(period:String = "daily") async{
        let urlString = "https://freehoroscopeapi.com/api/v1/get-horoscope/\(period)?sign=\(horoscope.id)"
        guard let url = URL(string: urlString) else { return }
        do {
                let (data, response) = try await URLSession.shared.data(from: url)

                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("Error de conexión")
                    return
                }

                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

                let result = (json?["data"] as? [String: Any])?["horoscope"] as? String

                if let result = result {
                    //predictionToShare = result
                    predictionTextView.text = result
                }

            } catch {
                print("Error API:", error.localizedDescription)
            }
        }
    
    /*
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
