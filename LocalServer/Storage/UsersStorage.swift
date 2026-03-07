//
//  UsersStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

struct UsersStorage: @unchecked Sendable {
	private(set) var users = _usersMock
	private(set) var usersResponse = _usersResponseMock
}

fileprivate var _usersResponseMock: UserListResponse {
	.init(
		itemsIDs: usersIDs,
		page: -1,
		id: UUID().uuidString
	)
}

fileprivate var _usersMock: [UserListItemResponse] {
	[
		.init(
			name: "Chester Marsh2",
			avatarURLString: "https://avatars.mds.yandex.net/i?id=50bac78cbc6170bc501e6b3edf42362018b6b4ed-6383766-images-thumbs",
			description: "daddsd",
			websiteURLString: "https://student13.students.practicum.org",
			nftsIDs: [
				nftsIDs[0],
				nftsIDs[1],
				nftsIDs[2]
			],
			rating: 5,
			id: usersIDs[0]
		),
		.init(
			name: "Audra Zimmerman1",
			avatarURLString: "https://i.pravatar.cc/150?img=3",
			description: "Audra Zimmerman Audra Zimmerman1",
			websiteURLString: "https://practicum.yandex.ru/java-developer/",
			nftsIDs: [
				nftsIDs[3],
				nftsIDs[4],
				nftsIDs[5],
				nftsIDs[6],
				nftsIDs[7],
				nftsIDs[8],
				nftsIDs[9],
				nftsIDs[10],
				nftsIDs[11]
			],
			rating: 2,
			id: usersIDs[1]
		),
		.init(
			name: "Joaquin Phoenix",
			avatarURLString: "https://letsenhance.io/static/8f5e523ee6b2479e26ecc91b9c25261e/1015f/MainAfter.jpg",
			description: "With a keen eye for emerging trends and a commitment to authenticity, I offer a diverse collection of digital assets that cater to collectors and investors alike.",
			websiteURLString: "https://practicum.yandex.ru/python-developer-plus/",
			nftsIDs: [
				nftsIDs[12],
				nftsIDs[13],
				nftsIDs[14],
				nftsIDs[15],
				nftsIDs[16],
				nftsIDs[17]
			],
			rating: 1,
			id: usersIDs[2]
		),
		.init(
			name: "Brendan Fraser",
			avatarURLString: "https://upload.wikimedia.org/wikipedia/commons/thumb/f/f7/Brendan_Fraser_October_2022.jpg/1200px-Brendan_Fraser_October_2022.jpg",
			description: "Я Брендан Фрейзер. Дизайнер из Казани, люблю цифровое искусство и бейглы. В моей коллекции уже 100  NFT, и еще больше — на моём сайте. Открыт к коллаборациям.",
			websiteURLString: "https://practicum.yandex.ru/qa-engineer-bootcamp/",
			nftsIDs: [
				nftsIDs[18],
				nftsIDs[19],
				nftsIDs[20]
			],
			rating: 4,
			id: usersIDs[3]
		),
		.init(
			name: "Eleanor York",
			avatarURLString: "https://www.pngfind.com/pngs/m/80-804949_profile-icon-for-the-politics-category-circle-hd.png",
			description: "For purely aesthetic reasons, I like this approach the most. The output-producing executable provides our shell the object schema and there is no need for un-labelled index",
			websiteURLString: "https://student24.students.practicum.org",
			nftsIDs: [],
			rating: 0,
			id: usersIDs[4]
		),
		.init(
			name: "Joaquin Phoenix Edited",
			avatarURLString: "https://images.iptv.rt.ru/images/cpt8sk3ir4sqiatbcj90.jpg",
			description: "Дизайнер из Казани, люблю цифровое искусство и бейглы. В моей коллекции уже 1000 NFT, и еще больше — на моём сайте. Открыт к коллаборациям. Edited",
			websiteURLString: "https://practicum.yandex.ru/interface-designer/",
			nftsIDs: [
				nftsIDs[21],
				nftsIDs[22],
				nftsIDs[23],
				nftsIDs[24],
				nftsIDs[25],
				nftsIDs[26],
				nftsIDs[27],
				nftsIDs[28],
				nftsIDs[29],
				nftsIDs[30],
				nftsIDs[31],
				nftsIDs[32],
				nftsIDs[33],
				nftsIDs[34],
				nftsIDs[35],
				nftsIDs[36],
				nftsIDs[37],
				nftsIDs[38],
				nftsIDs[39],
				nftsIDs[40]
			],
			rating: 5,
			id: usersIDs[5]
		),
		.init(
			name: "Florine Buck",
			avatarURLString: "https://cdn.akamai.steamstatic.com/apps/dota2/videos/dota_react/heroes/renders/earthshaker.png",
			description: "learn it all2323",
			websiteURLString: "https://practicum.yandex.ru/cpp/",
			nftsIDs: [],
			rating: 1,
			id: usersIDs[6]
		),
		.init(
			name: "Lynnette Cunningham",
			avatarURLString: "https://avatars.mds.yandex.net/get-shedevrum/14810012/img_dc6143fba35211efbf2f463786c64669/orig",
			description: "Учусь в прекрасном месте- Яндекс Практикум. Постигаю основы iOS разработки",
			websiteURLString: "https://practicum.yandex.ru/python-free/",
			nftsIDs: [
				nftsIDs[41],
				nftsIDs[42],
				nftsIDs[43],
				nftsIDs[44],
				nftsIDs[45],
				nftsIDs[46],
				nftsIDs[47]
			],
			rating: 4,
			id: usersIDs[7]
		),
		.init(
			name: "Travis Scott",
			avatarURLString: "https://avatars.githubusercontent.com/u/118300374?s=52",
			description: nil,
			websiteURLString: "https://practicum.yandex.ru/promo/courses/profession-designer",
			nftsIDs: [],
			rating: 3,
			id: usersIDs[8]
		),
		.init(
			name: "Jhon Doe",
			avatarURLString: "https://1avatara.ru/pic/men/man0016.jpg",
			description: "Дизайнер из Казани, люблю цифровое искусство и бейглы. В моей коллекции уже 100 NFT, и еще больше — на моём сайте.",
			websiteURLString: "https://practicum.yandex.ru/brand-management/",
			nftsIDs: [
				nftsIDs[48],
				nftsIDs[49],
				nftsIDs[50],
				nftsIDs[51],
				nftsIDs[52],
				nftsIDs[53],
				nftsIDs[54],
				nftsIDs[55],
				nftsIDs[56]
			],
			rating: 5,
			id: usersIDs[9]
		),
		.init(
			name: "Arctik & Astik",
			avatarURLString: "https://images.sk-static.com/images/media/profile_images/artists/4498418/huge_avatar",
			description: "Musician",
			websiteURLString: "https://google.com",
			nftsIDs: [
				nftsIDs[57],
				nftsIDs[58],
				nftsIDs[59]
			],
			rating: 4,
			id: usersIDs[10]
		),
		.init(
			name: "Lana Reyesass",
			avatarURLString: "https://upload.wikimedia.org/wikipedia/commons/thumb/a/a4/Felix_for_Judy_-_Svg.svg/1200px-Felix_for_Judy_-_Svg.svg.png",
			description: nil,
			websiteURLString: "https://practicum.yandex.ru/market-analysis/",
			nftsIDs: [],
			rating: 2,
			id: usersIDs[11]
		)
	]
}
