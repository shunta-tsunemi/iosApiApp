//
//  ApiViewController.swift
//  ApiApp
//
//  Created by 常見駿太 on 2025/11/16.
//

import UIKit
import Alamofire        // 追加
import AlamofireImage   // 追加

class ApiViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    // UITableViewDelegate, UITableViewDataSource追加
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var statusLabel: UILabel!
    
    var shopArray: [ApiResponse.Result.Shop] = []   // 追加
    var apiKey: String = ""                         // 追加
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ここから
        tableView.delegate = self
        tableView.dataSource = self
        
        // APIキー読み込み
        let filePath = Bundle.main.path(forResource: "ApiKey", ofType:"plist" )
        let plist = NSDictionary(contentsOfFile: filePath!)!
        apiKey = plist["key"] as! String
        print("APIキー読み込み完了")
        // shopArray読み込み
        updateShopArray()
        // ここまで追加
    }
    
    // ここから
    func updateShopArray() {
        let parameters: [String: Any] = [
            "key": apiKey,
            "start": 1,
            "count": 20,
            "keyword": "ランチ",
            "format": "json"
        ]
        AF.request("https://webservice.recruit.co.jp/hotpepper/gourmet/v1/", method: .get, parameters: parameters).responseDecodable(of: ApiResponse.self) { response in
            // レスポンス受信処理
            switch response.result {
            case .success(let apiResponse):
                print("受信データ: \(apiResponse)")
                self.shopArray = apiResponse.results.shop
                self.statusLabel.text = ""
                print("ステータスラベルクリア")
            case .failure(let error):
                print(error)
                self.shopArray = []
                self.statusLabel.text = "データの取得が失敗しました"
            }
            self.tableView.reloadData()
            print("updateShopArray終了")
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return shopArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ShopCell
        let shop = shopArray[indexPath.row]
        let url = URL(string: shop.logo_image)!
        cell.logoImageView.af.setImage(withURL: url)
        cell.shopNameLabel.text = shop.name
        
        return cell
    }
    // ここまで追加
    @IBAction func tapFavoriteButton(_ sender: UIButton) {
    }
    
}
