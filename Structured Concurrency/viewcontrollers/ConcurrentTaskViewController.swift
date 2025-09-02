//
//  ConcurrentViewController.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/1/25.
//

import UIKit

class ConcurrentTaskViewController: UIViewController {

    private let stackView = UIStackView()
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
        loadImages()
    }
    
    deinit {
        print("DEINIT Concurrent Task")
    }
    
    private func appendImageViews() {
        for _ in 0..<5 {
            let imageView = UIImageView()
            imageView.layer.borderColor = UIColor.black.cgColor
            imageView.layer.borderWidth = 1
            imageView.contentMode = .scaleAspectFit
            imageViews.append(imageView)
        }
    }
    
    private func loadImages() {
        Task {
            for imageView in imageViews {
                Task {
                    imageView.image = try await loadImage()
                }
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

