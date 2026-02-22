//
//  LazyImageView.swift
//  lazyLoadingDemo
//
//  Created by CodeCat15 on 7/25/20.
//  Copyright © 2020 CodeCat15. All rights reserved.
//

import Foundation
import UIKit

/*
 Lazy loading in swift along with image caching in swift are two most important topics and the most commonly used feature in any iOS application. For the demo, we are fetching images from an API and displaying them in a UIImageView inside the UITableView.

 Many beginners when displaying image from the server face the problem of UITableView freeze or having a glitch while scrolling the UITableView

 In this video, I will present an example where we use lazy loading with UITableView in swift to resolve that issue. Along with lazy loading, I will also explain how we can cache an image in swift using NSCache.

 Now it's important that I say that I am just explaining the general concept of lazy loading and image caching here with a small example of what they are and what problem they solve.

 There are way better libraries that you can use which handle many complex scenarios for lazy loading an image like the one I mention in this video which is SDWebImage.
 */

class LazyImageView: UIImageView
{

    private let imageCache = NSCache<AnyObject, UIImage>()

    func loadImage(fromURL imageURL: URL, placeHolderImage: String)
    {
        self.image = UIImage(named: placeHolderImage)

        if let cachedImage = self.imageCache.object(forKey: imageURL as AnyObject)
        {
            debugPrint("image loaded from cache for =\(imageURL)")
            self.image = cachedImage
            return
        }

        DispatchQueue.global().async {
            [weak self] in

            if let imageData = try? Data(contentsOf: imageURL)
            {
                debugPrint("image downloaded from server...")
                if let image = UIImage(data: imageData)
                {
                    DispatchQueue.main.async {
                        self!.imageCache.setObject(image, forKey: imageURL as AnyObject)
                        self?.image = image
                    }
                }
            }
        }
    }
}
