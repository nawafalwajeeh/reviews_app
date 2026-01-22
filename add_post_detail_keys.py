import json
import os

en_path = r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_en.arb"
ar_path = r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_ar.arb"

def add_post_detail_keys(path, lang):
    with open(path, 'r', encoding='utf-8-sig') as f:
        data = json.load(f)
    
    keys_en = {
        "following": "Following",
        "follow": "Follow",
        "edit": "Edit",
        "delete": "Delete",
        "likedBy": "Liked by",
        "editPost": "Edit Post",
        "title": "Title",
        "content": "Content",
        "deletePost": "Delete Post",
        "deletePostConfirmation": "Are you sure you want to delete this post?",
        "reply": "Reply",
        "viewCountReplies": "View {count} replies"
    }

    keys_ar = {
        "following": "متابع",
        "follow": "متابعة",
        "edit": "تعديل",
        "delete": "حذف",
        "likedBy": "أعجب به",
        "editPost": "تعديل المنشور",
        "title": "العنوان",
        "content": "المحتوى",
        "deletePost": "حذف المنشور",
        "deletePostConfirmation": "هل أنت متأكد أنك تريد حذف هذا المنشور؟",
        "reply": "رد",
        "viewCountReplies": "عرض {count} من الردود"
    }

    correct_keys = keys_en if lang == 'en' else keys_ar
    data.update(correct_keys)
    
    # Placeholders for viewCountReplies
    data["@viewCountReplies"] = {
        "placeholders": {
            "count": {
                "type": "int"
            }
        }
    }

    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

add_post_detail_keys(en_path, 'en')
add_post_detail_keys(ar_path, 'ar')

print("Post detail keys added to ARB files successfully.")
