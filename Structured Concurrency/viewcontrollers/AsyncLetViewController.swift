//
//  AsyncLetViewController.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/1/25.
//

import UIKit

class AsyncLetViewController: UIViewController {

    private let stackView = UIStackView()
    private var imageViews = [UIImageView]()
    
    private var imageLoadTask: Task<Void, Error>?
    
    func loadImage() async throws -> UIImage? {
        let (data, _) = try await URLSession.shared.data(from: imageUrl)
        return UIImage(data: data)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        appendImageViews()
        setupView()
        loadImages()
        addCancelButtonToStackView()
    }
    
    deinit {
        print("DEINIT Serial ASYNC")
    }
    
    private func appendImageViews() {
        for _ in 0..<4 {
            let imageView = UIImageView()
            imageView.layer.borderColor = UIColor.black.cgColor
            imageView.layer.borderWidth = 1
            imageView.contentMode = .scaleAspectFit
            imageViews.append(imageView)
        }
    }
    
    private func loadImages() {
        imageLoadTask = Task {
            
            async let task0 = loadImage()
            async let task1 = loadImage()
            
            let (image0, image1): (UIImage?, UIImage?) = try await (task0, task1)
            
            imageViews[0].image = image0
            imageViews[1].image = image1
            
            async let task2 = loadImage()
            async let task3 = loadImage()
            
            let (image2, image3): (UIImage?, UIImage?) = try await (task2, task3)
            
            imageViews[2].image = image2
            imageViews[3].image = image3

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
    
    private func addCancelButtonToStackView() {
        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Cancel Tasks", for: .normal)
        cancelButton.addAction(
            UIAction { [weak self] _ in
                self?.imageLoadTask?.cancel()
            },
            for: .touchUpInside
        )
        
        stackView.addArrangedSubview(cancelButton)
    }
}


