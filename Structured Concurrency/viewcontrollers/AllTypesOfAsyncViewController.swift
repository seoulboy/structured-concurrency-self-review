//
//  Untitled.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/2/25.
//

import UIKit

class AllTypesOfAsyncViewController: UIViewController {

    private let stackView = UIStackView()
    private let imageViewCount = 5
    private var imageViews = [UIImageView]()
    
    func loadImage() async throws -> UIImage? {
        let (data, _) = try await URLSession.shared.data(from: imageUrl)
        return UIImage(data: data)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        appendImageViews()
        setupView()
        loadImages2()
    }
    
    private func appendImageViews() {
        for _ in 0..<imageViewCount {
            let imageView = UIImageView()
            imageView.layer.borderColor = UIColor.black.cgColor
            imageView.layer.borderWidth = 1
            imageView.contentMode = .scaleAspectFit
            imageViews.append(imageView)
        }
    }
    
    // Concurrent Loading (1) - With nested Tasks -> Not Structured Concurrency
    private func loadImages() {
        Task {
            Task {
                let image = try await loadImage()
                if let image {
                    await MainActor.run {
                        imageViews[0].image = image
                    }
                } else {
                    imageViews[0].backgroundColor = .red
                }
            }
            
            Task {
                let image = try await loadImage()
                if let image {
                    await MainActor.run {
                        imageViews[1].image = image
                    }
                } else {
                    imageViews[1].backgroundColor = .red
                }
            }
            
            Task {
                let image = try await loadImage()
                if let image {
                    await MainActor.run {
                        imageViews[2].image = image
                    }
                } else {
                    imageViews[2].backgroundColor = .red
                }
            }
            
            Task {
                let image = try await loadImage()
                if let image {
                    await MainActor.run {
                        imageViews[3].image = image
                    }
                } else {
                    imageViews[3].backgroundColor = .red
                }
            }
            
            Task {
                let image = try await loadImage()
                if let image {
                    await MainActor.run {
                        imageViews[4].image = image
                    }
                } else {
                    imageViews[4].backgroundColor = .red
                }
            }
        }
    }
    
    // Concurrent Loading (2) - With async let - Structured Concurrency
    private func loadImages2() {
        Task {
            async let task0 = loadImage()
            async let task1 = loadImage()
            async let task2 = loadImage()
            async let task3 = loadImage()
            async let task4 = loadImage()
            
            let (image0, image1, image2, image3, image4) = try await (task0, task1, task2, task3, task4)
            
            imageViews[0].image = image0
            imageViews[1].image = image1
            imageViews[2].image = image2
            imageViews[3].image = image3
            imageViews[4].image = image4
        }
    }
    
    
    // Concurrent Loading (3) - With TaskGroup - Structured Concurrency
    // load concurrently, wait for all, then apply to view
    private func loadImages3() {
        Task {
            let imageLoadTask = await withTaskGroup(of: UIImage?.self) { group in
                
                for _ in 0..<imageViewCount {
                    group.addTask { [weak self] in
                        return try? await self?.loadImage()
                    }
                }
                
                var images = [UIImage?]()
                
                for await image in group {
                    images.append(image)
                }
                
                return images
            }
            
            imageViews.enumerated().forEach { index, imageView in
                imageView.image = imageLoadTask[index]
            }
        }
    }
    
    // Concurrent Loading (3) - With TaskGroup - Structured Concurrency
    // load concurrently, apply to view on each load
    
    private func loadImages4() {
        Task {
            let _ = await withTaskGroup(of: (Int, UIImage?).self) { group in
                
                for i in 0..<imageViewCount {
                    group.addTask { [weak self] in
                        return (i, try? await self?.loadImage())
                    }
                }
                
                for await (i, image) in group {
                    await MainActor.run {
                        imageViews[i].image = image
                    }
                }
            }
        }
    }
    
    // Serial Loading (1) - With await line by line
    private func loadImages5() {
        Task {
            imageViews[0].image = try await loadImage()
            
            imageViews[1].image = try await loadImage()
            
            imageViews[2].image = try await loadImage()
            
            imageViews[3].image = try await loadImage()
            
            imageViews[4].image = try await loadImage()
        }
    }
    
    // Serial Loading (2) - With await + for loop - equal to serial loading 1
    private func loadImages6() {
        Task {
            for i in 0..<imageViewCount {
                imageViews[i].image = try await loadImage()
            }
        }
    }

    private func setupView() {
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        imageViews.forEach { stackView.addArrangedSubview($0) }
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
}
